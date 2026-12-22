import Foundation
import Darwin

enum Pace: String, Codable {
    case unknown, early, onTrack, ahead, exhausted
}

struct Reading: Codable, Equatable {
    let provider: String
    let minutes: Int
    let usedPercent: Double
    let resetAt: Int?
    let receivedAt: Int
    var pace = Pace.unknown
    var runOutAt: Int?
    var unusedAtResetPercent: Int?

    init(_ provider: String, _ row: Window, at time: Int) {
        self.provider = provider
        minutes = row.minutes
        usedPercent = row.used
        resetAt = row.reset
        receivedAt = time
        if row.used == 100 { pace = .exhausted; return }
        guard let reset = row.reset, row.current(time) else { return }
        let duration = minutes * 60
        let elapsed = duration - (reset - time)
        guard elapsed >= 0 else { return }
        if row.used == 0 {
            pace = .onTrack
            unusedAtResetPercent = 100
            return
        }
        guard elapsed >= min(300, duration / 10) else { pace = .early; return }
        guard row.used * Double(duration) > Double(elapsed * 100) else {
            pace = .onTrack
            unusedAtResetPercent = Int((100 - row.used * Double(duration) / Double(elapsed)).rounded())
            return
        }
        pace = .ahead
        runOutAt = reset - duration + Int(Double(elapsed * 100) / row.used)
    }

    var underPace: Int? {
        guard let unusedAtResetPercent, unusedAtResetPercent >= 20,
              let resetAt, minutes * 60 - (resetAt - receivedAt) >= 86400 else { return nil }
        return unusedAtResetPercent
    }

    var speedUp: String? {
        guard underPace != nil, usedPercent > 0, let resetAt else { return nil }
        let elapsed = Double(minutes * 60 - (resetAt - receivedAt)), left = Double(resetAt - receivedAt)
        let most = ((100 - usedPercent) * elapsed / (usedPercent * left) * 10 + 1e-6).rounded(.down) / 10
        let rate = most > 10 ? "10x+" : "~\(most.formatted(.number.precision(.fractionLength(0...1))))x"
        return "Use \(rate) your average rate so far to finish the week at zero"
    }

    func label(_ now: Int) -> String {
        switch pace {
        case .unknown: return "Pace · Unknown"
        case .early: return "Pace · Too early"
        case .onTrack: return underPace.map { "Under pace · ~\($0)% unused at reset" } ?? "On pace"
        case .exhausted: return "Pace · Limit reached"
        case .ahead:
            guard let end = runOutAt, end > now else { return "Pace · Check usage" }
            let date = Date(timeIntervalSince1970: Double(end))
            return "Pace · Out ~" + date.formatted(.dateTime.weekday(.abbreviated).hour().minute())
        }
    }
}

final class StatusFile {
    private let directory: URL
    private var fd: Int32 = -1
    private var previous: [Reading]?
    private let name = "status.json"

    init(directory: URL = FileManager.default.homeDirectoryForCurrentUser
        .appendingPathComponent("Library/Application Support/Window Meter")) {
        self.directory = directory
    }

    deinit { _ = remove() }

    func remove() -> Bool {
        guard fd >= 0 else { return true }
        guard unlinkat(fd, name, 0) == 0 || errno == ENOENT else { return false }
        close(fd)
        fd = -1
        previous = nil
        return true
    }

    func publish(_ board: Board, now: Int) -> Bool {
        guard board.preferences.statusFile, !board.demo else { return remove() }
        let rows = [("claude", board.claude), ("codex", board.codex)].flatMap { provider, feed -> [Reading] in
            guard let time = feed.received else { return [] }
            return feed.live(now).map { Reading(provider, $0, at: time) }
        }
        guard previous != rows else { return true }
        if fd < 0 {
            guard mkdir(directory.path, 0o700) == 0 || errno == EEXIST else { return false }
            let dir = open(directory.path, O_RDONLY | O_DIRECTORY | O_NOFOLLOW | O_CLOEXEC | O_EXLOCK | O_NONBLOCK)
            guard dir >= 0 else { return false }
            var info = stat()
            guard fstat(dir, &info) == 0, info.st_uid == geteuid(), info.st_mode & 0o777 == 0o700 else {
                close(dir)
                return false
            }
            fd = dir
        }
        let temp = UUID().uuidString
        let file = openat(fd, temp, O_WRONLY | O_CREAT | O_EXCL | O_CLOEXEC, 0o600)
        guard file >= 0 else { return false }
        defer { close(file); unlinkat(fd, temp, 0) }
        guard let bytes = try? JSONEncoder().encode(rows),
              bytes.withUnsafeBytes({ write(file, $0.baseAddress, $0.count) }) == bytes.count,
              renameat(fd, temp, fd, name) == 0 else { return false }
        previous = rows
        return true
    }
}
