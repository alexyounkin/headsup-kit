# HeadsUp Kit

A starter kit to build your own Mac widget that shows your Claude and Codex plan usage. The widget is a small black pill at the top of the screen. On a MacBook with a camera notch, it wraps around the notch. When you move the pointer over it, a panel opens with each usage window, the percent used and the reset time.

This kit has no app code. It has an idea, a spec and a prompt. You give the prompt to a coding agent (Claude Code, Codex or a similar tool), and the agent writes the app for you.

Not affiliated with or endorsed by Anthropic or OpenAI. "Claude", "Claude Code", "Codex" and "ChatGPT" are trademarks of their owners. This kit only refers to them.

> **Read [USAGE-SOURCES.md](USAGE-SOURCES.md) before you build.** Some of the Claude reads use interfaces that Anthropic does not document. One of them is probably not permitted by the current Anthropic terms. The Codex read uses a documented interface.

## What it looks like

These pictures are mock drawings with made-up numbers. They are not screenshots.

The resting pill. Claude's ring is on the left of the notch and Codex's ring is on the right. Each ring shows the window that is nearest to its limit.

![Mock of the resting pill around the camera notch](assets/pill.svg)

The panel that opens when you hover. It has one row for each usage window, the reset time and a countdown, the free resets, and a list of limits that reset soon with capacity not used. With two or more Claude accounts, a switch (`1` · `2` · `Both` · `Total`) selects the Claude view.

![Mock of the hover panel with usage rows and the account switch](assets/panel.svg)

## What is in here

| File | What it is for |
| --- | --- |
| [PROMPT.md](PROMPT.md) | The build prompt. Paste it into a coding agent to build your own widget. |
| [SPEC.md](SPEC.md) | The pill and the panel: states, colours, thresholds, the account switch, reset times and reminders. |
| [USAGE-SOURCES.md](USAGE-SOURCES.md) | How the widget reads Claude and Codex usage, which reads are documented, and what the current terms say. |
| [CREDITS.md](CREDITS.md) | Open-source projects that do similar work. No code from them is in this kit. |
| [LEGAL.md](LEGAL.md) | Terms, tokens, trademarks. Read it before you publish anything. |
| [assets/](assets/) | The two mock drawings above (SVG). |

## Quick start

1. Read [SPEC.md](SPEC.md). Change the parts that you want to be different.
2. Read [USAGE-SOURCES.md](USAGE-SOURCES.md). Select the Claude read that you accept (see "Which Claude read to use").
3. Open a new, empty folder. Give [PROMPT.md](PROMPT.md) to a coding agent, with SPEC.md and USAGE-SOURCES.md.
4. Let the agent build and test in small steps. Look at the `--snapshot` pictures that it makes.

## Prerequisites

- A Mac with macOS 14 or later. A camera notch is not necessary: without a notch, the pill is a 22 pt bar.
- Apple's Command Line Tools (`xcode-select --install`). The prompt asks for `swiftc` only, with no Xcode project.
- Claude Code, signed in, if you want Claude usage.
- The Codex CLI or the ChatGPT desktop app, signed in, if you want Codex usage.
- A coding agent to write the app.

## Where the idea comes from

The idea comes from HeadsUp, a private Mac app that also tracks coding-agent sessions. This kit describes only its usage widget, in new words. It contains no HeadsUp code.
