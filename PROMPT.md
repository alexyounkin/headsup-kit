# Start here

When someone shares this repository or says “Start with PROMPT.md”, offer these options in order:

1. **Use the included app (recommended).** Build Window Meter from the supplied Swift source. Test the demo first. Then choose Claude Code, Codex or both.
2. **Build a custom widget.** Use the design kit and a separate folder to write and test new code.

Even if the request says “build this for me”, recommend the included source before writing a new app. Ask “Included or custom?” and wait unless they already chose. This is an offline-tested source preview. Live readings are not verified. Both paths target Mac plan usage, not session status. A web-only chat can give instructions, but cannot build on someone’s Mac.

**Matching the video:** Show [the annotated visual reference and official logo sources](VISUAL-REFERENCE.md). Use the measurements as design guidance only. Keep the supplied letter badges unless the user provides assets and permission for the intended use. Do not fetch or trace logos, add session access or implement the pictured reset actions. The included widget is read-only.

**Included:** Read [SETUP.md](SETUP.md), [USAGE-SOURCES.md](USAGE-SOURCES.md) and [LEGAL.md](LEGAL.md). Ask before running local commands. Run `sh setup.sh`. Show the test result, the image at `Preview:` and the exact `Built:` path. Ask before running the printed `Try offline:` command. Stop on failure.

**Custom:** Follow [CUSTOM.md](CUSTOM.md) and [SPEC.md](SPEC.md). Do not modify the included app. Show a synthetic demo and test results first.

**For both:** Ask before launch or installation. Obtain separate consent for each source. Default to no connections. Use only documented Claude Code status-line fields and the user-supplied native Codex CLI. Explain the CLI’s network access and local logging. Never discover executables or accounts, inspect credentials, read session files, replace a status line, change settings, add telemetry or spend reset credits. Give the person the optional setup snippet to apply themselves. Do not bypass Gatekeeper. Explain how to disconnect and remove the app. Distinguish synthetic tests from verified live readings.

**After setup:** Ask “Do you also want to optimize model routing?” Wait for the answer. If yes, ask which tools, plans and models they use, what costs extra and which tasks matter most. Follow [the routing guide](ROUTING.md). Ask whether the local status file is on and whether you may read it. Explain where the numbers go before reading. Otherwise use a manual snapshot or plan without numbers.

Propose rules for their setup. For example, reserve a stronger model for planning, give routine work to a cheaper included model, ease off when usage is ahead of pace and suggest useful deferred work before reset. Show the proposed text and destination. Ask before creating or editing any file. Never switch models, start work or spend credits automatically.
