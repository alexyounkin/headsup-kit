# Make your plan last

Start with the work that must fit before reset. Check both windows. A week with room left does not help if the five-hour limit stops you first.

For example, halfway through the week with 75% used, the same average rate would exhaust the plan in about 28 hours. Try these rules:

- Use a stronger model for planning, hard bugs and final review. Give small edits and routine tests to a cheaper model **only if your plan covers it**. Check whether both models share the same limit.
- If usage runs ahead of time, defer optional tasks. Near reset, use spare capacity for a review you already need. Keep a reserve for urgent work.
- Ask before changing models or starting work. Do not enable paid fallback or spend reset credits.

## Where to put the rules

Ask the agent to draft the rules first. Check the scope before you approve an edit. Keep personal plan details out of shared files.

| Tool | One place for instructions |
| --- | --- |
| [Claude Code](https://code.claude.com/docs/en/memory) | Project `./CLAUDE.md` |
| [Codex](https://developers.openai.com/codex/guides/agents-md/) | Repository root `AGENTS.md` |
| [Capy](https://docs.capy.ai/instructions) | Personal Drive root `AGENTS.md` for your own threads in that organization |
| [OpenCode](https://opencode.ai/docs/rules/) | `AGENTS.md` in the project directory |
| [OpenRouter](https://openrouter.ai/docs/guides/features/presets) | Check the client’s instructions. OpenRouter presets are service settings, not a local project file. |
| Chat only | Paste the rules into the conversation. Choose the model yourself. |

Instructions guide recommendations. They do not enforce spending limits. Check billing in your tool. A provider subscription does not guarantee API access at no extra cost.

## Optional local snapshot

With **Local status file** on, Window Meter replaces `~/Library/Application Support/Window Meter/status.json` when readings change. It contains a JSON array. Each row has `provider` (`claude` or `codex`), `minutes`, `usedPercent`, `receivedAt`, `pace` and, when known, `resetAt`, `runOutAt` and `unusedAtResetPercent`. Times are Unix seconds. No history or account IDs. The file is independent of **Weekly pace**.

Only let a trusted agent read it with permission. Other apps running as you can also read it. A hosted agent can send those numbers off your Mac. A cloud workspace cannot assume access to this path. A manual snapshot works too.

1. Check `receivedAt` against the current time. Ignore future readings, readings at least 15 minutes old and windows past reset. A missing file or row means unknown, not zero. Claude Code supplies updates only while running. Receipt time does not prove the provider recalculated usage.
2. `onTrack` (**On pace**) means usage is at or below the fraction of time elapsed. `ahead` means faster use. Only `ahead` has a projected `runOutAt` (for example, **Pace · Out ~Sun 7:22 PM**). If that time has passed (**Pace · Check usage**), ask for fresh data. `exhausted` (**Pace · Limit reached**) means 100% used. Only `onTrack` has `unusedAtResetPercent`, the share projected to be left at reset at the same average rate. For the provider with the most to spare, compare rows with `minutes` 10080 and pick the highest. It is rough on the first day of a week, so the widget shows **Under pace · ~35% unused at reset** only after one day and from 20%.
3. Skip estimates marked `early` (**Pace · Too early**) or `unknown` (**Pace · Unknown**). The widget waits five minutes for nonzero use in normal windows. A missing reset prevents a forecast. Bursts and provider policy changes can make the estimate wrong.
