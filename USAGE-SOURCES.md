# Read-only usage sources

Use only the two documented interfaces below. Start with both off. The user signs in through each provider’s own software. The widget must never handle sign-in material. If a source is not available, show that state and stop. Do not fall back to another method.

**Preview status:** Both adapters passed synthetic tests only. No live readings or provider network behavior have been verified. [Setup](SETUP.md) explains how to opt in.

## Claude Code status line

[Claude Code’s status-line guide](https://code.claude.com/docs/en/statusline) describes a command that receives JSON on standard input. The full object can include private session details. Parse only these fields in memory:

| Window | Percentage used | Reset time |
|---|---|---|
| Five hours | `rate_limits.five_hour.used_percentage` | `rate_limits.five_hour.resets_at` |
| Seven days | `rate_limits.seven_day.used_percentage` | `rate_limits.seven_day.resets_at` |

Percentages run from 0 to 100. Reset times are Unix seconds. Only forward window lengths, percentages and reset times to the widget through a local user-only channel. Discard the input. Do not write the full object to a file or print it for debugging.

This requires an eligible plan and an active Claude Code session. Fields can appear only after a model reply and disappear after a reset. Do not send a prompt just to get a reading. This interface does not document an extra reset balance. If the user already has a status line, leave it unchanged and skip this source.

Window Meter’s helper uses an owner-only named pipe, `local.windowmeter.standalone.fifo`, in the temporary folder. Other processes running as the same user could access it. Both ends must use the same temporary folder. If the widget is closed, it drops the update. If multiple sessions report, the latest update wins. The helper prints only a short percentage summary to the status line.

The user can compare readings with [Claude Code’s `/usage` command](https://code.claude.com/docs/en/commands).

## Codex app-server

Use the [documented app-server protocol](https://developers.openai.com/codex/app-server/) with a trusted local Codex executable that the user explicitly selects. Pass arguments directly, not through a shell. The CLI manages its own sign-in and can contact OpenAI. Review [CLI configuration](https://developers.openai.com/codex/config-reference/) before enabling it. Disable analytics and telemetry exporters for the child process without changing saved settings.

Window Meter requests those overrides on each invocation. They do not prevent the CLI from creating local state and database logs. The widget itself does not save usage history or display raw CLI messages. It runs the CLI with a minimal environment and the default user home. Custom profiles and shell launchers are not supported. Leave this source off if you need a different profile or a guarantee of no local logs.

1. Start `codex app-server` over standard input and output. Use newline-delimited JSON.
2. Send `initialize` with a neutral client name and version. Wait for success, then send `initialized`.
3. Send `{"id":2,"method":"account/rateLimits/read"}`. Accept only the matching response. Ignore unrelated messages. Stop the child after the reply or a 30-second timeout. Allow one read at a time, at most once every five minutes.
4. From `result.rateLimits.primary` and `secondary`, use `usedPercent`, `windowDurationMins` and `resetsAt`. Read duration from the field, not the slot position. Show unknown if a reset time is absent. Do not guess a missing duration.

The [response schema](https://github.com/openai/codex/blob/6917ab0a79a48140416f18268e0221dd44b5cd62/codex-rs/app-server-protocol/schema/json/v2/GetAccountRateLimitsResponse.json) also defines `result.rateLimitResetCredits`. If present, display `availableCount`, including an explicit zero. Missing is not zero. The detail list may be partial. Show only the earliest `expiresAt` from listed entries with `status` equal to `available`. If no expiry is known, show only the count. Hide stale or expired balances until the next fresh read. Do not retain identifiers or add action buttons.

The user can compare readings with the [Codex usage dashboard](https://chatgpt.com/codex/settings/usage).

## Limits

These interfaces report plan limits, not whether a coding session is working or waiting. Their availability varies by product version and plan. A documented interface does not replace the [provider terms](LEGAL.md).
