import Foundation
import Darwin

struct Preferences {
    var claude = false
    var codex = false
    var pace = false
    var statusFile = false
}

struct Window: Codable, Equatable {
    let minutes: Int
    let used: Double
    let reset: Int?

    var label: String {
        if minutes == 10080 { return "Week" }
        if minutes % 1440 == 0 { return "\(minutes / 1440)d" }
        return minutes % 60 == 0 ? "\(minutes / 60)h" : "\(minutes)m"
    }

    var percentage: String { "\(Int(used.rounded(.down)))%" }

    func current(_ now: Int) -> Bool {
        (0...100).contains(used) && (1...525600).contains(minutes)
            && (reset.map { $0 > now && $0 - now <= 366 * 86400 } ?? true)
    }

}

struct ResetSummary: Decodable, Equatable {
    let count: Int
    let expiry: Int?

    init(count: Int, expiry: Int?) {
        self.count = count
        self.expiry = expiry
    }

    private enum Keys: CodingKey { case availableCount, credits }
    private struct Detail: Decodable {
        let status: String?
        let expiresAt: Int?
    }

    init(from decoder: Decoder) throws {
        let fields = try decoder.container(keyedBy: Keys.self)
        count = try fields.decode(Int.self, forKey: .availableCount)
        let details = try? fields.decode([Detail].self, forKey: .credits)
        expiry = count > 0 ? details?.filter { $0.status == "available" }.compactMap(\.expiresAt).min() : nil
    }
}

struct Feed {
    var windows: [Window] = []
    var status = "Off"
    var received: Int?
    var resets: ResetSummary?

    mutating func update(_ rows: [Window], at now: Int, resets: ResetSummary? = nil) {
        self.resets = resets
        windows = rows.filter { $0.current(now) }.sorted { $0.minutes < $1.minutes }
        received = now
        status = windows.isEmpty ? "No current limits" : ""
    }

    func currentResets(_ now: Int) -> ResetSummary? {
        guard let received, received <= now, now - received < 900,
              let resets, resets.count >= 0 else { return nil }
        if let expiry = resets.expiry, expiry <= now || expiry > 253402300799 { return nil }
        return resets
    }

    func live(_ now: Int) -> [Window] {
        guard let received, received <= now, now - received < 900 else { return [] }
        return windows.filter { $0.current(now) }
    }

    func note(_ now: Int) -> String {
        if !status.isEmpty { return status }
        if live(now).isEmpty { return "Waiting for fresh limits" }
        return "Updated \((now - (received ?? now)) / 60)m ago"
    }
}

struct StatusInput: Decodable {
    struct Limits: Decodable {
        struct Entry: Decodable {
            let used_percentage: Double
            let resets_at: Int?
        }
        let five_hour: Entry?
        let seven_day: Entry?
    }
    let rate_limits: Limits?

    static func windows(_ bytes: Data, now: Int) -> [Window] {
        guard let limits = try? JSONDecoder().decode(Self.self, from: bytes).rate_limits else { return [] }
        return [(300, limits.five_hour), (10080, limits.seven_day)].compactMap { minutes, entry in
            guard let entry else { return nil }
            let row = Window(minutes: minutes, used: entry.used_percentage, reset: entry.resets_at)
            return row.current(now) ? row : nil
        }
    }
}

final class StatusPipe {
    static let path: String = {
        let tmp = getenv("TMPDIR").map { String(cString: $0) } ?? NSTemporaryDirectory()
        return URL(fileURLWithPath: tmp).appendingPathComponent("local.windowmeter.standalone.fifo").path
    }()
    let fd: Int32
    private var pending = Data()

    static func valid(_ fd: Int32) -> Bool {
        var info = stat()
        return fstat(fd, &info) == 0 && info.st_uid == getuid()
            && info.st_mode & S_IFMT == S_IFIFO && info.st_mode & 0o077 == 0
    }

    init?() {
        guard mkfifo(Self.path, 0o600) == 0 || errno == EEXIST else { return nil }
        fd = open(Self.path, O_RDWR | O_NONBLOCK | O_NOFOLLOW | O_CLOEXEC)
        guard fd >= 0, Self.valid(fd) else {
            if fd >= 0 { close(fd) }
            return nil
        }
    }

    deinit { close(fd) }

    static func send(_ rows: [Window]) {
        let fd = open(path, O_WRONLY | O_NONBLOCK | O_NOFOLLOW | O_CLOEXEC)
        guard fd >= 0 else { return }
        defer { close(fd) }
        guard valid(fd), var data = try? JSONEncoder().encode(rows), data.count < 500 else { return }
        data.append(10)
        _ = data.withUnsafeBytes { Darwin.write(fd, $0.baseAddress!, data.count) }
    }

    func receive() -> [Window]? {
        var bytes = [UInt8](repeating: 0, count: 4096)
        let n = Darwin.read(fd, &bytes, bytes.count)
        guard n > 0 else { return nil }
        pending.append(contentsOf: bytes.prefix(n))
        var latest: [Window]?
        while let end = pending.firstIndex(of: 10) {
            let line = pending.prefix(upTo: end)
            if let rows = try? JSONDecoder().decode([Window].self, from: line), rows.count <= 2 {
                latest = rows
            }
            pending.removeSubrange(...end)
        }
        if pending.count > 512 { pending.removeAll() }
        return latest
    }
}

enum CodexReader {
    struct Reply: Decodable {
        struct Result: Decodable {
            struct Limits: Decodable {
                struct Entry: Decodable {
                    let usedPercent: Double
                    let windowDurationMins: Int?
                    let resetsAt: Int?
                }
                let primary: Entry?
                let secondary: Entry?
            }
            let rateLimits: Limits?
            let rateLimitResetCredits: ResetSummary?

            private enum Keys: CodingKey { case rateLimits, rateLimitResetCredits }

            init(from decoder: Decoder) throws {
                let fields = try decoder.container(keyedBy: Keys.self)
                rateLimits = try fields.decodeIfPresent(Limits.self, forKey: .rateLimits)
                rateLimitResetCredits = try? fields.decode(ResetSummary.self, forKey: .rateLimitResetCredits)
            }
        }
        let id: Int?
        let result: Result?
    }

    static func read(_ path: String, timeout: Double = 30) -> (windows: [Window], resets: ResetSummary?)? {
        guard path.hasPrefix("/"), FileManager.default.isExecutableFile(atPath: path) else { return nil }
        let task = Process(), input = Pipe(), output = Pipe()
        task.executableURL = URL(fileURLWithPath: path)
        task.arguments = ["app-server", "-c", "analytics.enabled=false", "-c", "otel.exporter=\"none\"",
                          "-c", "otel.trace_exporter=\"none\"", "-c", "otel.metrics_exporter=\"none\""]
        task.environment = ["PATH": "/usr/bin:/bin", "HOME": NSHomeDirectory(), "TMPDIR": NSTemporaryDirectory()]
        task.currentDirectoryURL = URL(fileURLWithPath: "/")
        task.standardInput = input
        task.standardOutput = output
        task.standardError = FileHandle.nullDevice
        do { try task.run() } catch { return nil }
        defer {
            try? input.fileHandleForWriting.close()
            if task.isRunning { task.terminate() }
        }
        func send(_ message: String) -> Bool {
            do { try input.fileHandleForWriting.write(contentsOf: Data((message + "\n").utf8)); return true }
            catch { return false }
        }
        guard send(#"{"id":1,"method":"initialize","params":{"clientInfo":{"name":"window_meter","title":"Window Meter","version":"0.2.0"}}}"#) else { return nil }
        let end = ProcessInfo.processInfo.systemUptime + timeout
        var descriptor = pollfd(fd: output.fileHandleForReading.fileDescriptor, events: Int16(POLLIN), revents: 0)
        var buffer = Data(), initialized = false
        var bytes = [UInt8](repeating: 0, count: 8192)
        while ProcessInfo.processInfo.systemUptime < end {
            let ms = max(1, Int32((end - ProcessInfo.processInfo.systemUptime) * 1000))
            guard poll(&descriptor, 1, ms) > 0 else { return nil }
            let n = Darwin.read(descriptor.fd, &bytes, bytes.count)
            guard n > 0, buffer.count + n < 1048576 else { return nil }
            buffer.append(contentsOf: bytes.prefix(n))
            while let index = buffer.firstIndex(of: 10) {
                let line = buffer.prefix(upTo: index)
                buffer.removeSubrange(...index)
                guard let reply = try? JSONDecoder().decode(Reply.self, from: line) else { continue }
                if reply.id == 1 && !initialized {
                    guard reply.result != nil, send(#"{"method":"initialized","params":{}}"#),
                          send(#"{"id":2,"method":"account/rateLimits/read"}"#) else { return nil }
                    initialized = true
                } else if initialized && reply.id == 2 {
                    guard let limits = reply.result?.rateLimits else { return nil }
                    let windows: [Window] = [limits.primary, limits.secondary].compactMap { entry in
                        guard let entry, let minutes = entry.windowDurationMins else { return nil }
                        return Window(minutes: minutes, used: entry.usedPercent, reset: entry.resetsAt)
                    }
                    return (windows, reply.result?.rateLimitResetCredits)
                }
            }
        }
        return nil
    }
}
