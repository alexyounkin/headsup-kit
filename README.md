# HeadsUp Kit

Build a small Mac widget that shows how much of your Claude Code and Codex plans you’ve used and when each limit resets.

**This is a design kit, not an app.** It includes a prompt, a specification and two mockups. There’s no executable, installer or download to run. A coding agent writes the app on your Mac.

## Start here

You need macOS 14 or later, Apple’s Command Line Tools and a coding agent that can work in a local folder. An offline demo needs no provider account. Live readings require a supported plan and a signed-in CLI for each source you choose.

Give your agent the repository link and this instruction:

> Start with [PROMPT.md](PROMPT.md). Build the offline demo in a new folder first. Show me the results before connecting either source. Ask before running commands, installing anything or changing settings.

## What to build

![Design sketch: two rings around a camera notch](assets/pill.svg)

The left ring represents Claude Code. The right ring represents Codex. Each shows the highest percentage used across that provider’s current windows. Hover to see each percentage, the local reset time and a countdown.

![Example panel with five-hour and weekly usage, reset times and optional Codex reset count](assets/panel.svg)

These drawings use invented values. [SPEC.md](SPEC.md) describes the layout and tests.

## Choose either source or both

- **Claude Code:** Use the documented status line. Readings depend on activity and plan support. Keep any existing status line intact.
- **Codex:** Use the documented app-server read through a trusted CLI path you supply. The CLI can contact OpenAI. Extra reset counts are optional and read-only.

See [usage sources](USAGE-SOURCES.md) for the data each interface provides. The design excludes session tracking, account switching and automatic actions. Check your plan’s [terms](LEGAL.md) before enabling a live source.

## Optional agent tip

This kit does not connect to an agent or monitor your account. For a one-time check, type only the window lengths, percentages and time left into a trusted chat. A hosted chat sends those numbers outside your Mac. Do not share account details or screenshots.

> Example: 5h window 88% used, 42 minutes left. Week 71% used, 18 hours left. Which resets first? Flag usage at 85% or more. Flag at least 20% unused with a day or less left. Mention a longer countdown only if I supply it. Don’t take action.

Here the five-hour window resets first. The week has 29% left. These are ordinary renewals, not extra reset credits.

## Credits

Design references: [Vibe Notch (formerly Claude Island)](https://github.com/farouqaldori/vibe-notch) for session status near the notch and [CodexBar](https://github.com/steipete/CodexBar) for menu bar usage meters. This kit includes no code or artwork from either project.

[Credits and notices](CREDITS.md) · [MIT license](LICENSE)

Not affiliated with or endorsed by Anthropic or OpenAI.
