import AppKit
import SwiftUI

func checkPace(_ now: Int, stage: URL) {
    func week(_ used: Double, elapsed: Int = 302400) -> Window {
        Window(minutes: 10080, used: used, reset: now + 604800 - elapsed)
    }
    func read(_ row: Window) -> Reading { Reading("claude", row, at: now) }
    precondition(read(week(0, elapsed: 0)).pace == .onTrack)
    precondition(read(week(20, elapsed: 299)).pace == .early)
    precondition(read(week(20, elapsed: 300)).runOutAt == now + 1200)
    precondition(read(week(50)).pace == .onTrack && read(week(50)).runOutAt == nil)
    precondition(read(week(20)).pace == .onTrack && read(week(20)).unusedAtResetPercent == 60)
    precondition(read(week(20)).label(now) == "Under pace · ~60% unused at reset")
    precondition(read(week(40)).label(now) == "Under pace · ~20% unused at reset" && read(week(41)).label(now) == "On pace")
    precondition(read(week(50)).unusedAtResetPercent == 0 && read(week(75)).unusedAtResetPercent == nil)
    precondition(read(week(0, elapsed: 86399)).label(now) == "On pace" && read(week(0, elapsed: 86400)).label(now) == "Under pace · ~100% unused at reset")
    precondition(read(week(20)).speedUp == "Use ~4x your average rate so far to finish the week at zero")
    precondition(read(week(40)).speedUp!.hasPrefix("Use ~1.5x ") && read(week(5)).speedUp!.hasPrefix("Use 10x+ "))
    precondition(read(week(30, elapsed: 345600)).speedUp!.hasPrefix("Use ~3.1x "), "3.11 rounds down")
    precondition(read(week(0)).speedUp == nil && read(week(41)).speedUp == nil && read(week(75)).speedUp == nil)
    let short = read(Window(minutes: 300, used: 10, reset: now + 9000))
    precondition(short.unusedAtResetPercent == 80 && short.underPace == nil)
    precondition(read(week(100)).pace == .exhausted)
    precondition(read(week(10, elapsed: -1)).pace == .unknown)
    let missing = StatusInput.windows(Data(#"{"rate_limits":{"five_hour":{"used_percentage":7}}}"#.utf8), now: now)
    precondition(missing.count == 1 && read(missing[0]).pace == .unknown)
    let dir = stage.appendingPathComponent(UUID().uuidString)
    let url = dir.appendingPathComponent("status.json")
    let file = StatusFile(directory: dir)
    let fm = FileManager.default
    func mode(_ path: URL) -> Int { try! fm.attributesOfItem(atPath: path.path)[.posixPermissions] as! Int }
    func rows() -> [Reading] { try! JSONDecoder().decode([Reading].self, from: Data(contentsOf: url)) }
    var b = Board()
    precondition(!b.preferences.pace && !b.preferences.statusFile)
    precondition(file.publish(b, now: now) && !fm.fileExists(atPath: url.path))
    b.preferences.statusFile = true
    b.demo = true
    precondition(file.publish(b, now: now) && !fm.fileExists(atPath: url.path))
    b.demo = false
    b.claude.update([week(75)], at: now)
    b.codex.update(missing + [Window(minutes: 300, used: 10, reset: now + 10)], at: now)
    precondition(file.publish(b, now: now))
    precondition(mode(dir) == 0o700 && mode(url) == 0o600)
    precondition(!StatusFile(directory: dir).publish(b, now: now))
    let json = try! JSONSerialization.jsonObject(with: Data(contentsOf: url)) as! [[String: Any]]
    precondition(Set(json[0].keys) == ["provider", "minutes", "usedPercent", "resetAt", "receivedAt", "pace", "runOutAt"])
    precondition(rows().count == 3 && rows()[0] == read(week(75)) && rows()[1].provider == "codex")
    precondition(rows()[0].pace == .ahead && rows()[0].runOutAt == now + 100800)
    precondition(rows().allSatisfy { $0.pace == .onTrack || $0.unusedAtResetPercent == nil })
    precondition(file.publish(b, now: now + 10) && rows().count == 2 && rows()[0].receivedAt == now)
    precondition(file.publish(b, now: now + 900) && rows().isEmpty)
    b.preferences.statusFile = false
    precondition(file.publish(b, now: now) && !fm.fileExists(atPath: url.path))
    b.preferences.statusFile = true
    precondition(file.publish(b, now: now) && file.remove() && !fm.fileExists(atPath: url.path))
    try! fm.removeItem(at: dir)
    try! fm.createSymbolicLink(at: dir, withDestinationURL: stage)
    precondition(!file.publish(b, now: now))
    try! fm.removeItem(at: dir)
}

@MainActor func check() {
    let now = epoch()
    let sample = """
    {"unrelated":"discard-me","rate_limits":{"five_hour":{"used_percentage":42.5,"resets_at":\(now+4320)},"seven_day":{"used_percentage":71,"resets_at":\(now+66000)}}}
    """
    precondition(StatusPipe.path.hasPrefix(FileManager.default.currentDirectoryPath + "/build/"))
    checkPace(now, stage: URL(fileURLWithPath: StatusPipe.path).deletingLastPathComponent())
    let pipe = StatusPipe()!
    defer { unlink(StatusPipe.path) }
    func status(_ message: String) -> String {
        let process = Process(), input = Pipe(), output = Pipe()
        process.executableURL = URL(fileURLWithPath: CommandLine.arguments[1])
        process.arguments = ["--status-line"]
        process.standardInput = input
        process.standardOutput = output
        try! process.run()
        try! input.fileHandleForWriting.write(contentsOf: Data(message.utf8))
        try! input.fileHandleForWriting.close()
        process.waitUntilExit()
        precondition(process.terminationStatus == 0)
        return String(decoding: output.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
    }
    precondition(status(sample) == "5h 42%  Week 71%\n")
    var board = Board(demo: true)
    board.preferences = Preferences(claude: true, codex: true)
    board.claude.update(pipe.receive()!, at: now)
    precondition(board.claude.windows.map(\.used) == [42.5, 71])
    precondition(status("{}") == "\n" && pipe.receive() == [])
    precondition(status("not-json") == "\n" && pipe.receive() == [])
    let rows = CodexReader.read(CommandLine.arguments[2], timeout: 5)!
    board.codex.update(rows.windows, at: now, resets: rows.resets)
    precondition(board.claude.currentResets(now) == nil)
    let summary = board.codex.currentResets(now)!
    precondition(summary.count == 2 && abs(summary.expiry! - now - 172800) < 30)
    precondition(board.codex.currentResets(now + 900) == nil)
    func credits(_ field: String, after delay: Int = 0) -> ResetSummary? {
        let json = #"{"id":2,"result":{"rateLimits":{}"# + field + "}}"
        let result = try! JSONDecoder().decode(CodexReader.Reply.self, from: Data(json.utf8)).result!
        precondition(result.rateLimits != nil)
        var source = Feed()
        source.update([], at: now, resets: result.rateLimitResetCredits)
        return source.currentResets(now + delay)
    }
    precondition(credits("") == nil)
    precondition(credits(#","rateLimitResetCredits":null"#) == nil)
    precondition(credits(#","rateLimitResetCredits":{"availableCount":-1}"#) == nil)
    precondition(credits(#","rateLimitResetCredits":{"availableCount":"bad"}"#) == nil)
    precondition(credits(#","rateLimitResetCredits":{"availableCount":0}"#) == ResetSummary(count: 0, expiry: nil))
    precondition(credits(#","rateLimitResetCredits":{"availableCount":4,"credits":null}"#) == ResetSummary(count: 4, expiry: nil))
    precondition(credits(#","rateLimitResetCredits":{"availableCount":2,"credits":[{"status":"available","expiresAt":null}]}"#) == ResetSummary(count: 2, expiry: nil))
    let timed = #","rateLimitResetCredits":{"availableCount":3,"credits":[{"status":"available","expiresAt":\#(now + 15)}]}"#
    precondition(credits(timed)?.count == 3 && credits(timed, after: 15) == nil)
    precondition(credits(#","rateLimitResetCredits":{"availableCount":1,"credits":[{"status":"available","expiresAt":1}]}"#) == nil)
    precondition(board.codex.live(now).map(\.label) == ["5h", "Week"])
    precondition(board.codex.windows.map(\.used) == [88, 23])
    precondition(board.codex.live(now + 900).isEmpty)
    precondition(CodexReader.read("relative") == nil)
    precondition(CodexReader.read(CommandLine.arguments[2] + "-error", timeout: 2) == nil)
    precondition(CodexReader.read(CommandLine.arguments[2] + "-timeout", timeout: 0.3) == nil)
    precondition(!Window(minutes: 300, used: 101, reset: nil).current(now))
    precondition(!Window(minutes: 300, used: 76, reset: now).current(now))
    precondition(Window(minutes: 300, used: 100, reset: now + 900).current(now))
    precondition(Window(minutes: 300, used: 0, reset: nil).current(now))
    _ = NSApplication.shared
    let overlay = Overlay(claude: false, cli: nil, demo: true)
    let compact = overlay.panel.frame
    precondition(!overlay.panel.isVisible && compact.height > 0)
    overlay.update(pointer: NSPoint(x: compact.midX, y: compact.midY))
    precondition(overlay.expanded && overlay.panel.frame.height > compact.height && overlay.panel.frame.width >= 420)
    overlay.update(pointer: NSPoint(x: compact.midX, y: compact.minY - 500))
    precondition(!overlay.expanded && overlay.panel.frame.size == compact.size)
    overlay.settings = true
    overlay.update(pointer: NSPoint(x: compact.midX, y: compact.minY - 500))
    precondition(overlay.expanded && (180...300).contains(overlay.panel.frame.height))
    overlay.change(\.claude)
    overlay.change(\.codex)
    precondition(overlay.pipe == nil && overlay.board.claude.windows.isEmpty && overlay.board.codex.windows.isEmpty)
    overlay.change(\.claude)
    overlay.change(\.codex)
    precondition(overlay.pipe == nil && overlay.board.claude.windows.count == 2 && overlay.board.codex.windows.count == 2)
    let dir = URL(fileURLWithPath: StatusPipe.path).deletingLastPathComponent().appendingPathComponent(UUID().uuidString)
    let offline = Overlay(claude: false, cli: nil, demo: false, statusFile: StatusFile(directory: dir))
    offline.change(\.statusFile)
    let path = dir.appendingPathComponent("status.json").path
    precondition(FileManager.default.fileExists(atPath: path))
    NotificationCenter.default.post(name: NSApplication.willTerminateNotification, object: offline)
    precondition(!FileManager.default.fileExists(atPath: path))
    try! FileManager.default.removeItem(at: dir)
    offline.change(\.claude)
    offline.change(\.codex)
    precondition(!offline.board.preferences.claude && !offline.board.preferences.codex)
    for (name, expanded, gap) in [("demo", true, 180), ("notch", false, 180), ("flat", false, 0), ("empty", true, 0), ("settings", true, 180), ("pace", true, 180)] {
        var preview = name == "empty" ? Board() : board
        if name == "settings" { preview.demo = false }
        preview.preferences.pace = name == "pace"
        if name == "pace" || name == "demo" { preview.claude.windows[1] = Window(minutes: 10080, used: 71, reset: now + 302400) }
        let view = Pill(board: preview, now: now, gap: CGFloat(gap),
                        height: gap == 0 ? 22 : 36, expanded: expanded, settings: name == "settings", allowedClaude: true, allowedCodex: true)
        let host = FirstClick(rootView: view)
        let size = host.fittingSize
        precondition(size.width >= CGFloat(gap + 60) && size.height >= 22)
        let render = ImageRenderer(content: view.padding(12).background(Color(white: 0.89)))
        render.scale = 2
        let image = NSBitmapImageRep(cgImage: render.cgImage!)
        let stage = URL(fileURLWithPath: CommandLine.arguments[2]).deletingLastPathComponent()
        try! image.representation(using: .png, properties: [:])!.write(to: stage.appendingPathComponent("\(name).png"))
    }
    print("Passed: status command → FIFO, fake app-server handshake → limits, reset count and expiry, settings, pace, private status file, offscreen hover, six panel renders")
}
