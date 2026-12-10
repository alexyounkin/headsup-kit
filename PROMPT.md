# Build prompt

Copy all of the block below into a new session of a coding agent (Claude Code, Codex, Cursor or a similar tool). Give it [SPEC.md](SPEC.md) and [USAGE-SOURCES.md](USAGE-SOURCES.md) from this kit. First, change the parts in angle brackets:

- `<APP NAME>`: your app's name. Do not use a provider's name.
- `<PREFIX>`: a short upper-case prefix for environment variables, for example `MYPILL`.
- `<CLAUDE READS>`: the Claude reads that you accept from USAGE-SOURCES.md, for example `A` or `A, B` or `D`. We recommend that you do not use `C`.

```text
Make a macOS app with the name <APP NAME>. It is a small black pill at the top centre of the screen that shows my Claude
and Codex plan usage. On a MacBook with a camera notch, the pill wraps around the notch. On hover, a panel opens
with each usage window, the percent used, the reset time and a countdown.

SPEC.md tells what the app does and how it looks. USAGE-SOURCES.md tells where the numbers come from. Follow both.
If they conflict with this prompt, ask me.

GROUND RULES
- Language: Swift 5. Frameworks: AppKit and SwiftUI, nothing more. Compile with the swiftc in Apple's Command
  Line Tools. Do not make an Xcode project. Do not add packages or code from other persons.
- macOS 14 or later. Build for this Mac's chip: -target "$(uname -m)-apple-macos14.0".
- Write your own code. You can read open-source projects for ideas (CodexBar, vibe-notch). If you copy any code,
  keep that project's copyright and license text, and tell me which files you copied from.
- Environment variables use the prefix <PREFIX>_.
- Do not change the files or sign-ins of Claude Code or Codex. Only read them. Do not refresh their tokens. Never
  open ~/.codex/auth.json.
- Use only these Claude reads from USAGE-SOURCES.md: <CLAUDE READS>. Use read E for Codex, and F only from the
  two-click button. No other network calls. No analytics.
- Keep personal values out of the repo. Tokens stay in the Keychain. Add a .gitignore for build output.
- If a step will cause a macOS permission prompt (for example Keychain), tell me why before you do it.
- Do one step at a time. When a step is complete, build, run the tests, and show me the output.

ARCHITECTURE
- One process. One Store (ObservableObject) on the main queue holds all state. One source class for each provider
  (ClaudeUsageSource, CodexUsageSource). Each source reads off the main thread, then sends its result to the
  Store on the main thread.
- main: an app delegate starts the panel and the sources. Flags: --demo uses sample data; --snapshot <dir>
  renders each state to a PNG and shows no window.
- Panel: a borderless, non-activating NSPanel at status-bar level that shows on all Spaces and over full-screen
  apps. A hosting view with a tracking area that is always active reports hover and accepts the first click.
- Layout: a pure type that calculates each width and height (notch sides, ring positions, panel width), so tests
  can check it without a window.
- Pure logic in its own files so tests can compile it alone: reply parsing, window labels, time formats, the
  Total calculation, read pacing and 429 backoff, reminder rules, account fingerprints.
- Config: every path and binary can be overridden by an environment variable (<PREFIX>_CLAUDE_BIN,
  <PREFIX>_CODEX_BIN, <PREFIX>_USAGE_CLAUDE_FIXTURE for a JSON file to use instead of the Claude read,
  <PREFIX>_DEBUG to log to stderr). All timing values are constants in one place.

STEP 1: THE PILL
- Do SPEC.md sections 1 to 3 with --demo data: placement on the pointer's display, the notch geometry, the two
  rings, colours, grey state, tooltips, click to open the usage pages, the right-click menu.

STEP 2: CODEX USAGE
- Do read E from USAGE-SOURCES.md. Parse primary and secondary windows, labels, and free-reset credits.
- Read every 5 minutes. If a read fails, keep the numbers from the last good read, and put the error in the hover text.

STEP 3: CLAUDE USAGE
- Do the Claude reads that I selected (<CLAUDE READS>). Obey the pacing in SPEC.md section 9: one read at a time,
  at most one each minute, backoff after 429, Retry-After as seconds or as a date, at most 6 hours.
- Detect an account change (SPEC.md section 9) and read again within a minute.

STEP 4: THE PANEL
- Do SPEC.md sections 4 and 6: the USAGE header, one section for each provider, meters, model-specific weekly
  limits, reset times in the three formats with the system 12/24-hour setting, countdowns, and the setting for
  reset details on a second line.

STEP 5: MORE CLAUDE ACCOUNTS AND THE SWITCH
- Read extra accounts 2 to 9 from the Keychain service "<APP NAME>", item names claude-account-2 to
  claude-account-9, label = display name. Read them at each poll.
- Do the 1 · 2 · Both · Total switch from SPEC.md section 5, with the hottest-account ring for Both and the
  average / first reset / sum rule for Total. Hide the switch with one account. Save the position.

STEP 6: FREE RESETS AND REMINDERS
- Do SPEC.md sections 7 and 8. Codex: list credits, the two-click Use reset with a 5-second arm, read F, one
  request at a time, a banner for each result, then read E again. Claude: show resets only if read B is selected;
  never spend one; the button opens https://claude.ai/settings/usage.
- Reminders fire one time each. Store the fired keys in UserDefaults (keep the last 200).

STEP 7: SETTINGS, BUILD, INSTALL
- Settings window from SPEC.md section 10. Changes apply at once and persist.
- build.sh: make build/<APP NAME>.app with LSUIElement in Info.plist (no Dock icon), compile with swiftc -O, and
  sign ad hoc (codesign --sign -), or with an identity from <PREFIX>_SIGNING_IDENTITY when it is set.
- install.sh: build, copy the app to ~/Applications, write a LaunchAgent (RunAtLoad, KeepAlive on a failed exit),
  bootout the old one, wait until it is gone (up to 5 s), then bootstrap the new one.
- uninstall.sh: bootout, remove the LaunchAgent, the app and its support folder, and delete the app's own
  Keychain items. Never touch Claude Code's Keychain item.

TESTS
- Small standalone swiftc test executables that compile only the files they need. The parsing, pacing, Total and
  reminder tests must also compile and run on Linux, so put Darwin-only imports behind #if canImport.
- Cover at least: usage reply parsing with and without fractional seconds; window labels; the three time formats
  and countdowns; 429 backoff and Retry-After (seconds, date, 6-hour cap); token states (none, expired, good);
  Total = average, first reset, sum of resets; Both picks the highest 5-hour use; a saved account that is gone
  falls back to Both; each reminder rule fires once; Codex reply parsing with null expiresAt; layout widths with
  and without a notch.
- --snapshot <dir> renders every state to PNG: resting, no data, banner, sticky banner, expanded with one and two
  Claude accounts, each switch position, and an armed Use reset button. Look at each PNG.

DONE MEANS
All tests pass. ./install.sh installs an app that runs and starts at login. The pill shows real numbers for my
accounts. Report what you checked on this Mac and what you could not test.
```

## Change it to suit you

- **Lowest risk.** Use Claude read D (status line) only. You lose free resets and multi-account, but the app reads no token.
- **Usage only, or more.** This prompt builds only the usage widget. To also show open Claude Code and Codex sessions in the pill, look at the projects in [CREDITS.md](CREDITS.md) for ideas.
- **Thresholds and timing.** Change the colour limits (60% and 85%), the poll time (5 minutes) and the reminder times in SPEC.md before you give it to the agent.
- **Alerts out of the Mac.** Add a macOS notification, or a POST to your own webhook (for example ntfy or a chat incoming webhook) when a window is hot. Keep the URL in a local file, not in the repo.
- **Look.** Change the name, the colours, the icons and the panel width.
- **Intel and Apple silicon in one app.** Build two times and join them with `lipo`.
