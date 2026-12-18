import AppKit
import SwiftUI

@MainActor func check() {
    let now = epoch()
    let sample = """
    {"unrelated":"discard-me","rate_limits":{"five_hour":{"used_percentage":42.5,"resets_at":\(now+4320)},"seven_day":{"used_percentage":71,"resets_at":\(now+66000)}}}
    """
    precondition(StatusPipe.path.hasPrefix(FileManager.default.currentDirectoryPath + "/build/"))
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
    let offline = Overlay(claude: false, cli: nil, demo: false)
    offline.change(\.claude)
    offline.change(\.codex)
    precondition(!offline.board.preferences.claude && !offline.board.preferences.codex)
    for (name, expanded, gap) in [("demo", true, 180), ("notch", false, 180), ("flat", false, 0), ("empty", true, 0), ("settings", true, 180)] {
        let view = Pill(board: name == "empty" ? Board() : board, now: now, gap: CGFloat(gap),
                        height: gap == 0 ? 22 : 36, expanded: expanded, settings: name == "settings")
        let host = FirstClick(rootView: view)
        let size = host.fittingSize
        precondition(size.width >= CGFloat(gap + 60) && size.height >= 22)
        let render = ImageRenderer(content: view.padding(12).background(Color(white: 0.89)))
        render.scale = 2
        let image = NSBitmapImageRep(cgImage: render.cgImage!)
        let stage = URL(fileURLWithPath: CommandLine.arguments[2]).deletingLastPathComponent()
        try! image.representation(using: .png, properties: [:])!.write(to: stage.appendingPathComponent("\(name).png"))
    }
    print("Passed: status command → FIFO, fake app-server handshake → limits, reset count and expiry, source-only settings, offscreen hover, five panel renders")
}
