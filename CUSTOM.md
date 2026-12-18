# Custom build prompt

Use this path only when the user chooses a new implementation rather than the [included source](SETUP.md). Work in a separate empty folder. Leave the supplied app, build scripts and existing settings unchanged.

## 1. Agree on the scope

Read [SPEC.md](SPEC.md), [USAGE-SOURCES.md](USAGE-SOURCES.md), [LEGAL.md](LEGAL.md) and [CREDITS.md](CREDITS.md). Explain the two optional sources and their limits. Ask for a neutral app name and a new empty folder. Ask before running commands. If you cannot run commands on the user’s Mac, say so.

Check macOS 14 or later and Apple’s Swift compiler with `sw_vers -productVersion` and `xcrun swiftc --version`. If tools are missing, stop and explain how the user can install Apple’s Command Line Tools.

## 2. Build an offline demo

Write independent Swift code using AppKit and SwiftUI. Use a unique bundle identifier. Build for the current Mac with Apple’s tools and an ad hoc signature. Use original shapes or text, not provider logos. Do not copy source code or media from another project.

Build the notch pill, hover panel and source controls from the specification. Start with both live sources off. Test with made-up values, a synthetic status line and a fake CLI. Display **Demo** while showing sample data. Do not read real files, sign-ins or settings to make the demo.

Show the user a preview, the local build path and actual test results. Ask before opening the app. Wait for a separate decision on each live source.

## 3. Enable only approved sources

- **Claude Code:** Use only the documented `rate_limits` status-line fields. Give the user the proposed command and explain that the full input can contain private data. Let the user configure it. If a command is already present, skip this source. Do not replace or chain it.
- **Codex:** Use only the absolute path to a trusted executable supplied by the user. Explain that the CLI can contact OpenAI. Use the documented app-server handshake and `account/rateLimits/read` only.
- **Neither:** Leave the app in demo mode. Do not search for accounts or executables.

Never inspect credentials, transcripts, personal configuration or browsing history. No undocumented requests, account changes, remote notifications, analytics, background login items or external exports. Do not take actions on usage limits. Stop if a provider, permission or billing prompt is unexpected.

## 4. Verify and hand over

Run the [acceptance checks](SPEC.md#acceptance-checks). Ask the user to compare live values in each enabled provider’s own interface. Do not capture screenshots of real data. Label any untested behavior clearly.

Ask before installation. Never bypass macOS security. Show how to pause a source, quit and remove the build. If the user added a status-line command, explain how to remove only that addition before deleting the app. Leave all other settings and files intact.
