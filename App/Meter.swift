import AppKit
import SwiftUI

func epoch() -> Int { Int(Date().timeIntervalSince1970) }

struct Board {
    var claude = Feed()
    var codex = Feed()
    var demo = false
    var preferences = Preferences()
    var fileError = false

    static func sample(_ now: Int) -> Board {
        var board = Board(demo: true)
        board.preferences = Preferences(claude: true, codex: true)
        board.claude.update([Window(minutes: 300, used: 42, reset: now + 4320),
                             Window(minutes: 10080, used: 71, reset: now + 66000)], at: now)
        board.codex.update([Window(minutes: 300, used: 88, reset: now + 2520),
                            Window(minutes: 10080, used: 23, reset: now + 183600)], at: now,
                           resets: ResetSummary(count: 2, expiry: now + 172800))
        return board
    }

}

func providerColor(_ claude: Bool) -> Color {
    claude ? Color(red: 1, green: 0.62, blue: 0.41) : Color(red: 0.40, green: 0.8, blue: 1)
}

struct Pill: View {
    let board: Board
    let now: Int
    let gap: CGFloat
    let height: CGFloat
    let expanded: Bool
    var credits = false
    var settings = false
    var allowedClaude = false
    var allowedCodex = false
    var change: (WritableKeyPath<Preferences, Bool>) -> Void = { _ in }
    var showSettings: () -> Void = {}
    var toggle: () -> Void = {}
    var quit: () -> Void = {}

    func badge(_ claude: Bool, small: Bool = false) -> some View {
        let color = providerColor(claude)
        return Text(claude ? "CC" : "CX")
            .font(.system(size: small ? 8 : 10, weight: .heavy, design: .rounded))
            .tracking(0.2).foregroundStyle(color)
            .frame(width: small ? 19 : 28, height: small ? 14 : 21)
            .background(color.opacity(0.18), in: RoundedRectangle(cornerRadius: small ? 4 : 6))
            .overlay(RoundedRectangle(cornerRadius: small ? 4 : 6).stroke(color.opacity(0.4), lineWidth: 0.7))
            .accessibilityHidden(true)
    }

    func ring(_ feed: Feed, name: String) -> some View {
        let peak = feed.live(now).map(\.used).max()
        return ZStack {
            Circle().stroke(Color.white.opacity(0.28), lineWidth: 2.5)
            if let peak {
                Circle().trim(from: 0, to: max(0.02, peak / 100))
                    .stroke(providerColor(name == "Claude Code"), style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
                    .rotationEffect(.degrees(-90))
            }
        }.frame(width: 14, height: 14).accessibilityElement()
            .accessibilityLabel(name).accessibilityValue(peak.map { "\(Int($0)) percent used" } ?? "No current limits")
    }

    func resetText(_ row: Window) -> String {
        guard let reset = row.reset else { return "Reset unknown" }
        let left = max(1, (reset - now + 59) / 60)
        let time = Date(timeIntervalSince1970: Double(reset)).formatted(.dateTime.weekday(.abbreviated).hour().minute())
        let delta = left >= 1440 ? "\(left / 1440)d \(left % 1440 / 60)h" :
            left >= 60 ? "\(left / 60)h \(left % 60)m" : "\(left)m"
        return "\(time)  ·  in \(delta)"
    }

    func section(_ title: String, _ feed: Feed) -> some View {
        let rows = feed.live(now)
        return VStack(spacing: 9) {
            HStack {
                badge(title == "Claude Code")
                Text(title).font(.system(size: 14, weight: .semibold))
                if board.preferences.pace, let time = feed.received,
                   let week = rows.first(where: { $0.minutes == 10080 }) {
                    let reading = Reading(title, week, at: time)
                    Text(reading.label(now))
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(reading.underPace == nil ? providerColor(title == "Claude Code") : .white.opacity(0.72))
                        .lineLimit(1).minimumScaleFactor(0.8)
                        .help(reading.speedUp ?? "")
                }
                Spacer()
                Text(feed.note(now)).foregroundStyle(.secondary)
            }
            ForEach(0..<rows.count, id: \.self) { i in
                let row = rows[i]
                HStack(spacing: 9) {
                    Text(row.label).frame(width: 42, alignment: .leading)
                    GeometryReader { geo in
                        Capsule().fill(.white.opacity(0.14))
                        Capsule().fill(providerColor(title == "Claude Code")).frame(width: geo.size.width * row.used / 100)
                    }.frame(height: 6)
                    Text(row.percentage).fontWeight(.semibold).frame(width: 38, alignment: .trailing)
                    Text(resetText(row)).foregroundStyle(.secondary).frame(width: 165, alignment: .trailing)
                }.monospacedDigit().lineLimit(1).minimumScaleFactor(0.78)
            }
        }
    }

    func option(_ title: String, _ detail: String, _ key: WritableKeyPath<Preferences, Bool>, available: Bool = true) -> some View {
        let on = board.preferences[keyPath: key]
        return Button(action: { change(key) }) {
            HStack(spacing: 10) {
                if key == \.pace || key == \.statusFile {
                    Image(systemName: key == \.pace ? "gauge.medium" : "doc.text")
                        .foregroundStyle(.mint).frame(width: 28)
                } else { badge(key == \.claude) }
                VStack(alignment: .leading, spacing: 3) {
                    Text(title).font(.system(size: 13, weight: .semibold))
                    Text(available || key == \.statusFile ? detail : "Not connected · see Setup").foregroundStyle(.white.opacity(0.72))
                }
                Spacer()
                Capsule().fill(on ? Color.mint : Color.white.opacity(0.24))
                    .frame(width: 33, height: 19)
                    .overlay(alignment: on ? .trailing : .leading) {
                        Circle().fill(on ? .black : .white).frame(width: 13, height: 13).padding(3)
                    }
            }.contentShape(Rectangle())
        }.buttonStyle(.plain).disabled(!available)
            .accessibilityLabel(title).accessibilityValue(available ? (on ? "On" : "Off") : "Not connected")
            .accessibilityHint(available ? detail : "Enable this source at launch")
    }

    var options: some View {
        VStack(alignment: .leading, spacing: 7) {
            option("Claude Code", board.demo ? "Sample status line" : "Local status line", \.claude, available: allowedClaude || board.demo)
            option("Codex", board.demo ? "Sample app-server" : "CLI checks every 5 min · uses network", \.codex, available: allowedCodex || board.demo)
            option("Weekly pace", "Estimate when usage will run out", \.pace)
            option("Local status file", board.demo ? "Unavailable in demo" : "Share usage with local tools until quit", \.statusFile, available: !board.demo)
            if board.fileError { Text("Check status.json permissions · see Setup").foregroundStyle(.orange) }
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                badge(true, small: true).padding(.trailing, 6)
                ring(board.claude, name: "Claude Code")
                Color.clear.frame(width: gap + 20)
                ring(board.codex, name: "Codex")
                badge(false, small: true).padding(.leading, 6)
            }.padding(.horizontal, 11).frame(height: height)
            if expanded {
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        Text(settings ? "SETTINGS" : "PLAN USAGE").tracking(1.7).fontWeight(.bold)
                        Spacer()
                        Text(board.demo ? "DEMO" : "Window Meter").foregroundStyle(.secondary)
                    }
                    if settings {
                        options
                    } else {
                        section("Claude Code", board.claude)
                        Divider()
                        section("Codex", board.codex)
                        if let resets = board.codex.currentResets(now) {
                            HStack {
                                Text("Extra resets: \(resets.count)").fontWeight(.semibold)
                                Spacer()
                                if let expiry = resets.expiry {
                                    let when = Date(timeIntervalSince1970: Double(expiry))
                                    Text("Earliest listed expiry: \(when.formatted(.dateTime.month().day().hour().minute()))")
                                        .foregroundStyle(.white.opacity(0.75))
                                }
                            }.padding(10).background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))
                        }
                        if credits {
                            Text("Design references: Vibe Notch (formerly Claude Island) for notch status and CodexBar for usage meters. No upstream code or artwork. See ThirdPartyNotices.txt.")
                                .foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    Divider()
                    HStack {
                        Button(settings ? "Done" : "Settings", action: showSettings)
                            .foregroundStyle(.mint).fontWeight(.semibold)
                        if !settings { Button("Credits", action: toggle).padding(.leading, 10) }
                        Spacer()
                        Button("Quit", action: quit)
                    }.buttonStyle(.plain)
                }.padding(.horizontal, 20).padding(.top, 9).padding(.bottom, 17).frame(width: max(420, gap + 72))
            } else if board.demo {
                Text("Demo")
                    .font(.system(size: 11, weight: .semibold)).foregroundStyle(.orange)
                    .padding(.horizontal, 14).padding(.bottom, 6)
            }
        }.font(.system(size: 12)).foregroundStyle(.white)
            .background(.black, in: UnevenRoundedRectangle(bottomLeadingRadius: expanded ? 20 : 11, bottomTrailingRadius: expanded ? 20 : 11))
            .environment(\.colorScheme, .dark)
    }
}

final class FirstClick: NSHostingView<Pill> {
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
}

final class MeterPanel: NSPanel {
    override var canBecomeKey: Bool { true }
}

@MainActor
final class Overlay {
    let panel = MeterPanel(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: true)
    var pipe: StatusPipe?
    let statusFile: StatusFile
    let allowedClaude: Bool
    var settings = false
    var generation = 0
    let cli: String?
    var board = Board()
    var expanded = false, credits = false, busy = false
    var nextRead = 0, lastPaint = 0
    var screen: NSScreen?
    var host: FirstClick?

    init(claude: Bool, cli: String?, demo: Bool, statusFile: StatusFile = StatusFile()) {
        self.statusFile = statusFile
        allowedClaude = claude
        pipe = claude ? StatusPipe() : nil
        self.cli = cli
        board.preferences = Preferences(claude: claude, codex: cli != nil)
        if demo { board = .sample(epoch()) }
        if claude { board.claude.status = pipe == nil ? "Local pipe unavailable" : "Waiting for status line" }
        if cli != nil { board.codex.status = "Connecting…" }
        panel.level = .statusBar
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.hidesOnDeactivate = false
        panel.allowsToolTipsWhenApplicationIsInactive = true
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]
        tick()
        NotificationCenter.default.addObserver(self, selector: #selector(cleanup(_:)), name: NSApplication.willTerminateNotification, object: nil)
        #if !CHECK
        panel.orderFrontRegardless()
        Timer.scheduledTimer(timeInterval: 0.18, target: self, selector: #selector(tick), userInfo: nil, repeats: true)
        #endif
    }

    @objc func cleanup(_ notification: Notification) { _ = statusFile.remove() }

    func syncFile() {
        board.fileError = !statusFile.publish(board, now: epoch())
    }

    func change(_ key: WritableKeyPath<Preferences, Bool>) {
        if key == \.statusFile && board.demo { return }
        if key == \.claude && !allowedClaude && !board.demo { return }
        if key == \.codex && cli == nil && !board.demo { return }
        board.preferences[keyPath: key].toggle()
        if key == \.claude {
            let enabled = board.preferences.claude
            pipe = enabled && !board.demo ? StatusPipe() : nil
            board.claude = enabled ? (board.demo ? Board.sample(epoch()).claude :
                Feed(status: pipe == nil ? "Local pipe unavailable" : "Waiting for status line")) : Feed()
        }
        if key == \.codex {
            generation += 1
            board.codex = board.preferences.codex ? (board.demo ? Board.sample(epoch()).codex :
                Feed(status: "Waiting for next check")) : Feed()
        }
        syncFile()
        lastPaint = 0
    }

    func toggleSettings() {
        settings.toggle()
        lastPaint = 0
        if settings { panel.makeKey() } else { panel.resignKey() }
    }

    @objc func tick() {
        update(pointer: NSEvent.mouseLocation)
    }

    func update(pointer: NSPoint) {
        let now = epoch()
        let over = settings || panel.frame.contains(pointer)
        let screens = NSScreen.screens
        let target = over && screens.contains(where: { $0 == screen }) ? screen :
            screens.first(where: { $0.frame.contains(pointer) }) ?? screens.first
        guard let display = target else { return }
        if let rows = pipe?.receive() {
            board.claude.update(rows, at: now)
            lastPaint = 0
        }
        if let cli, board.preferences.codex, !busy, now >= nextRead {
            let request = generation
            busy = true
            nextRead = now + 300
            DispatchQueue.global(qos: .utility).async {
                let rows = CodexReader.read(cli)
                DispatchQueue.main.async {
                    self.busy = false
                    guard request == self.generation else { return }
                    if let rows { self.board.codex.update(rows.windows, at: epoch(), resets: rows.resets) }
                    else { self.board.codex.status = self.board.codex.live(epoch()).isEmpty ? "Usage unavailable" : "Last read failed · cached" }
                    self.lastPaint = 0
                }
            }
        }
        if expanded == over && screen == display && now == lastPaint { return }
        if board.preferences.statusFile || board.fileError { syncFile() }
        expanded = over
        if !expanded { credits = false }
        screen = display
        lastPaint = now
        let left = display.auxiliaryTopLeftArea, right = display.auxiliaryTopRightArea
        let gap = max(0, (right?.minX ?? 0) - (left?.maxX ?? 0))
        let center = gap > 0 ? (left?.maxX ?? 0) + gap / 2 : display.frame.midX
        let view = Pill(board: board, now: now, gap: gap, height: max(22, display.safeAreaInsets.top), expanded: over,
                        credits: credits, settings: settings, allowedClaude: allowedClaude, allowedCodex: cli != nil,
                        change: { [weak self] in self?.change($0) },
                        showSettings: { [weak self] in self?.toggleSettings() },
                        toggle: { [weak self] in self?.credits.toggle(); self?.lastPaint = 0 },
                        quit: { NSApp.terminate(nil) })
        if let host { host.rootView = view }
        else { host = FirstClick(rootView: view); panel.contentView = host }
        guard let size = host?.fittingSize else { return }
        panel.setFrame(NSRect(x: center - size.width / 2, y: display.frame.maxY - size.height,
                              width: size.width, height: size.height), display: true)
    }
}

@main
struct WindowMeter {
    @MainActor static func main() {
        signal(SIGPIPE, SIG_IGN)
        let args = Array(CommandLine.arguments.dropFirst())
        if args == ["--status-line"] {
            var bytes = Data()
            while bytes.count <= 1048576 {
                let part = FileHandle.standardInput.readData(ofLength: 16384)
                if part.isEmpty { break }
                bytes.append(part)
            }
            let rows = bytes.count <= 1048576 ? StatusInput.windows(bytes, now: epoch()) : []
            StatusPipe.send(rows)
            print(rows.map { "\($0.label) \($0.percentage)" }.joined(separator: "  "))
            return
        }
        #if CHECK
        check()
        #else
        var cli: String?, claude = false
        let demo = args == ["--demo"]
        var options = args[...]
        while !options.isEmpty && !demo {
            switch options.removeFirst() {
            case "--claude": claude = true
            case "--codex":
                guard let path = options.popFirst(), path.hasPrefix("/") else { exit(2) }
                cli = path
            default: exit(2)
            }
        }
        let app = NSApplication.shared
        app.setActivationPolicy(.accessory)
        let overlay = Overlay(claude: claude, cli: cli, demo: demo)
        withExtendedLifetime(overlay) { app.run() }
        #endif
    }
}
