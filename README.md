# HeadsUp Kit

See how much of your Claude Code and Codex plans you’ve used without leaving your editor. A black pill sits around the MacBook notch, or at the top center of a display without one. Hover to see usage and reset times.

**Source preview.** Window Meter is included as Swift source. The offline demo and synthetic checks passed on Apple silicon. **Live readings have not been verified.** No prebuilt app or installer is included.

**Want the look from the video?** See the [annotated personal layout and official logo sources](VISUAL-REFERENCE.md). It shows where the marks, session indicators, usage bars and resets sit. Window Meter uses original letter badges, has no session list and cannot spend reset credits.

If a coding agent opened this link, start with [PROMPT.md](PROMPT.md). Offer the included widget first and the custom kit second.

| | Included app · recommended | Custom kit |
|---|---|---|
| Start with | [Window Meter setup](SETUP.md) | [Starter prompt](CUSTOM.md) |
| What the agent does | Compiles and tests the included Swift source on your Mac | Writes a separate app from the [design brief](SPEC.md) |
| What you choose | Claude Code, Codex, both or demo only | Layout, window labels and supported sources |

## Try it with your agent

> Start with PROMPT.md. Show me both options. I’d like to see the included app’s demo first. Ask before running commands, connecting a provider or changing anything on my Mac.

## Build it yourself

Use macOS 14 or later and Apple’s Command Line Tools. Download and expand the source. In Terminal, open that folder and run:

```sh
sh setup.sh
```

This builds [Window Meter](App/Meter.swift) and runs offline checks. Copy the `Try offline:` command printed at the end. It opens a demo with invented values and no connections. [Setup and removal](SETUP.md) explains how to opt in to either source.

![Design sketch of the compact usage rings](assets/pill.svg)

![Design sketch of the hover panel with sample readings](assets/panel.svg)

These are design sketches. The build generates actual demo previews locally.

## What the rings mean

Claude Code is on the left. Codex is on the right. Each ring shows the highest percentage used across the provider’s current windows. Color identifies the provider, not urgency. Gray means no fresh data.

- **Claude Code** supplies percentages through its status line after you opt in. Updates depend on Claude Code activity.
- **Codex** uses the native CLI you select. Window Meter asks every five minutes. The CLI can contact OpenAI and write its own local logs. Leave this source off if that is not acceptable.
- **Extra Codex resets** appear only when Codex reports a count. If available, the panel shows the earliest listed expiry. This is read-only. A normal window countdown is separate.

Window Meter is an independent implementation. It shows plan usage, not individual coding sessions. No chat history, account switching, automatic resets or login items. See [data flow and limitations](USAGE-SOURCES.md) and [removal](SETUP.md#remove).

## Choose your sources

Hover over the pill and select **Settings**. Pause or resume a connected source. **Done** returns to the readings. Preferences last until you quit. The copper **CC** badge means Claude Code. The blue **CX** badge means Codex. Both are original labels, not provider logos.

## Will your plan last until reset?

Two independent options in **Settings** start off. With **Weekly pace** on, hover to see **On pace**, an estimate like **Pace · Out ~Sun 7:22 PM**, or **Under pace · ~35% unused at reset** when you have room to use more, beside each provider. Hover **Under pace** for how much faster you could go, such as **Use ~1.8x**. **Local status file** lets a tool on your Mac read current windows and estimates. The widget never connects to an agent or changes models.

Use the [model routing guide](ROUTING.md) to plan which model to use for each task. Without a file, you can type a snapshot into a trusted chat. Sharing numbers with a hosted agent sends them outside your Mac. Skip names, screenshots and account details.

> Example only: 5h window 88% used, 42 minutes left. Week 71% used, 18 hours left. Which resets first? Flag usage at 85% or above. Flag at least 20% unused with a day or less left. Mention capacity returning in 15 minutes if at least half the window is used. If I supply a longer countdown, state it without guessing. Don’t take action.

The five-hour window resets first. The week has 29% left. These are ordinary window resets, not extra credits. Use fresh values each time.

## Credits

Design references: [Vibe Notch (formerly Claude Island)](https://github.com/farouqaldori/vibe-notch) for session status near the notch and [CodexBar](https://github.com/steipete/CodexBar) for menu bar usage meters. This kit includes no code or artwork from either project.

[Credits and notices](CREDITS.md) · [Legal notes](LEGAL.md) · [MIT license](LICENSE)

Not affiliated with or endorsed by Anthropic or OpenAI.
