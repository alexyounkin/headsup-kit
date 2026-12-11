# HeadsUp Kit

You pay for your Claude and Codex plans every month. Usage that you do not use is gone at the weekly reset. This kit helps you build a small Mac widget that shows how close you are to each limit. You can then use all of your plan every week, and you do not hit the limit before the week ends.

The widget is a small black pill at the top of the screen, around the MacBook camera notch. This kit has no app code. It has a spec and a prompt. A coding agent (Claude Code, Codex or a similar tool) uses them to build the widget for you.

Not affiliated with or endorsed by Anthropic or OpenAI.

## What it shows

![Mock of the resting pill around the camera notch](assets/pill.svg)

- **One ring for each provider.** Green under 60% used, amber from 60%, red from 85%.
- **Hover for the details.** It shows the 5-hour and weekly windows, the percent used, and when each window resets.
- **"Use it before it resets."** A reminder shows when a weekly window resets in less than a day and 20% or more is still not used.
- **More than one Claude account.** You can show each account, `Both`, or a `Total`.

![Mock of the hover panel with usage rows and the account switch](assets/panel.svg)

The pictures are mock drawings with made-up numbers.

## Files

| File | What it is for |
| --- | --- |
| [PROMPT.md](PROMPT.md) | The prompt that you give to a coding agent |
| [SPEC.md](SPEC.md) | What the pill and the panel do |
| [USAGE-SOURCES.md](USAGE-SOURCES.md) | Where the numbers come from. **Read the warnings in it before you build.** |
| [CREDITS.md](CREDITS.md) | Similar open-source projects. No code from them is in this kit. |
| [LEGAL.md](LEGAL.md) | Terms, tokens, trademarks |

## Start

1. Read [USAGE-SOURCES.md](USAGE-SOURCES.md) and select the Claude read that you accept.
2. Give [PROMPT.md](PROMPT.md), SPEC.md and USAGE-SOURCES.md to a coding agent in an empty folder.

You need a Mac with macOS 14 or later, Apple's Command Line Tools (`xcode-select --install`), and Claude Code or Codex with a sign-in.

## License

MIT. See [LICENSE](LICENSE).
