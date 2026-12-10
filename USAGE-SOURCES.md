# Usage sources

This file tells how the widget gets its numbers. Read the warnings and the [terms check](#terms-check) before you build.

> **Warning.** Most of the Claude reads below use interfaces that Anthropic does not document. They can change or stop at any time, with no notice. Some of them can be against Anthropic's terms. The Codex read is documented, but it can also change. Use these reads for your own accounts on your own Mac only, and at your own risk.

## Summary

| Read | Provider | Status | Risk |
| --- | --- | --- | --- |
| [A. Usage endpoint with Claude Code's sign-in](#a-claude-usage-endpoint) | Anthropic | **Undocumented** | Can change or break. Gray area under the terms (see below). |
| [B. Free resets block](#b-claude-free-resets) | Anthropic | **Undocumented** | Sends a Claude Code user agent. Same gray area, and more risk. |
| [C. Header read for setup-tokens](#c-claude-setup-token-header-read) | Anthropic | **Unofficial** (the headers are not documented for subscription use) | **Probably not permitted** by the current terms. Uses a small part of your plan at each read. |
| [D. Status-line data](#d-claude-status-line-the-documented-option) | Anthropic | **Documented** | Low. Numbers update only while Claude Code runs. |
| [E. `account/rateLimits/read` on `codex app-server`](#e-codex-app-server) | OpenAI | **Documented** | Low. Codex does its own sign-in. |
| [F. `account/rateLimitResetCredit/consume`](#f-codex-free-resets) | OpenAI | **Documented** | Spends a free reset. Ask before each use. |

## Claude

### A. Claude usage endpoint

This is the read that Claude Code's `/usage` command does. **Undocumented.**

- Request: `GET https://api.anthropic.com/api/oauth/usage`
- Headers: `Authorization: Bearer <access token>`, `anthropic-beta: oauth-2025-04-20`, `Accept: application/json`.
- Token: Claude Code keeps its sign-in in the macOS Keychain, in a generic password item with the service name `Claude Code-credentials`. Read it with Apple's own tool:

  ```sh
  /usr/bin/security find-generic-password -s "Claude Code-credentials" -w
  ```

  `security` is usually on that item's access list, so macOS shows no prompt. If a prompt shows, it names `Claude Code-credentials`. The value is JSON. Use `claudeAiOauth.accessToken`, and `claudeAiOauth.expiresAt` (milliseconds since 1970) to know if it expired.
- Reply: `five_hour` and `seven_day` objects, each with `utilization` (percent used) and `resets_at` (ISO 8601, with or without fractional seconds). The reply can also have `limits[]` entries with `kind` = `"weekly_scoped"`, `percent`, `scope.model.display_name` and `resets_at`. These are the model-specific weekly limits.
- Status codes: 200 is good. 401 or 403 means the sign-in expired or is not valid. 429 means "too many reads": obey `Retry-After` (see [SPEC.md](SPEC.md#9-timing-and-errors)).
- Rules for the app:
  - Only read the token. **Never** refresh it, write it, or send it to a host other than `api.anthropic.com`. Claude Code refreshes its own sign-in.
  - Claude Code uses the same rate limit. Read not more than one time each minute.

**Extra accounts.** For accounts 2 to 9 (see [SPEC.md](SPEC.md#5-the-claude-account-switch-1--2--both--total)), store a token in the app's own Keychain service, one item for each account:

```sh
security add-generic-password -U -s <APP NAME> -a claude-account-2 -l "Account 2" -w
```

With `-w` last, `security` asks for the value, so the token does not go into your shell history. The value can be a bare access token or a copy of Claude Code's credentials JSON from a second Claude Code sign-in (`CLAUDE_CONFIG_DIR`). Read A needs a token with the `user:profile` scope.

### B. Claude free resets

Some Claude plans get free limit resets. The same endpoint lists them. **Undocumented.**

- Add `?cedar_ember=1` to the read A URL.
- Claude lists resets only when the request identifies as a current Claude Code CLI: `User-Agent: claude-cli/<installed version> (external, cli)` and `x-app: cli`. Get the version from the installed `claude` (from a versioned install path, or from `claude --version` one time for each binary, with a 5 s timeout). With no `claude` binary, do read A only.
- Reply: a `cedar_ember` block with `eligible` (true or false) and `grants[]`. Each grant has `id`, `paused`, `resets_left`, `starts_at`, `ends_at` and `clears`.
- Use the block only when `eligible` is true. Keep grants that are not paused, that started, that did not expire, and that have `resets_left > 0`. If `clears` contains `seven_day`, it is a "Full reset". If not, it is a "Partial reset". Join grants with the same title and expiry. Ignore a block with more than 200 grants or more than 50 resets in total: that is not a normal reply.
- If Claude answers 400 or 403 to this query, stop the reset query for that sign-in and continue with read A.
- **Never** spend a Claude reset from the app. Open `https://claude.ai/settings/usage` instead.
- **Risk:** this read tells Anthropic's server that it is Claude Code when it is not. Think about this before you add it. You can leave it out: the widget works without free resets.

### C. Claude setup-token header read

A token from `claude setup-token` has only the inference scope. It does not have `user:profile`. So read A answers **HTTP 403** with the error `oauth_scope_insufficient`. **Unofficial.**

HeadsUp has a second way for these tokens:

- Send the smallest possible model request: `POST https://api.anthropic.com/v1/messages` with `Authorization: Bearer <token>`, `anthropic-beta: oauth-2025-04-20`, `anthropic-version: 2023-06-01`, a Haiku model, `max_tokens: 1` and a one-word user message.
- Do not use the reply text. Read the response headers:

| Header | Value |
| --- | --- |
| `anthropic-ratelimit-unified-5h-utilization` | 5-hour use, 0 to 1 |
| `anthropic-ratelimit-unified-5h-reset` | 5-hour reset, Unix seconds |
| `anthropic-ratelimit-unified-7d-utilization` | weekly use, 0 to 1 |
| `anthropic-ratelimit-unified-7d-reset` | weekly reset, Unix seconds |

- A 429 reply can also have these headers. Use them if they are there.
- These headers do not give free resets. An account on this read shows none.
- For an extra account with a bare token (or credentials JSON without `user:profile`), go directly to this read. Do not try read A first and get a 403 at each poll.
- **Cost:** each read uses a small part of your plan (about 23 tokens). At one read each 5 minutes, that is about 6,600 tokens each day for each account.
- **Risk:** this read uses a subscription token for a model request from an app that is not Claude Code. The current Anthropic text does not permit that (see [terms check](#terms-check)). We recommend that you do **not** use read C. Use read A with a full Claude Code sign-in, or read D.

### D. Claude status line: the documented option

Claude Code gives status-line scripts a JSON object on stdin. For Pro, Max and Ultra plans, that object has `rate_limits.five_hour` and `rate_limits.seven_day`, each with `used_percentage` (0 to 100) and `resets_at` (Unix seconds). These fields show only after the first model reply in a session, and Claude Code removes a window after its reset time. A short status-line script can write these numbers to a file, and the widget can read the file. **Documented** in the Claude Code status-line docs.

- Good: no Keychain read, no undocumented endpoint, no token in your app.
- Bad: the numbers change only while Claude Code runs. You get no free resets and only one account for each Claude Code sign-in.

### Which Claude read to use

| You want | Use |
| --- | --- |
| The lowest risk | D only |
| The full panel for your Claude Code sign-in | A (and B if you accept the risk) |
| A second account | A with a second Claude Code sign-in (`CLAUDE_CONFIG_DIR`). Not C. |

## Codex

### E. Codex app-server

Codex has a JSON-RPC interface: `codex app-server`. OpenAI documents it (see the [Codex App Server docs](https://learn.chatgpt.com/docs/app-server) and `codex-rs/app-server/README.md` in [openai/codex](https://github.com/openai/codex)). **Documented.** Codex does its own sign-in, so the widget never touches a token.

- Start `codex app-server`. It uses newline-delimited JSON on stdin and stdout.
- Send `initialize` (with `clientInfo` name and version), then the `initialized` notification, then `{"id":2,"method":"account/rateLimits/read"}`.
- Read stdout lines until the reply with id 2. Stop the process after it answers, or after 30 s.
- Find `codex` in this order: an environment variable for your app, the ChatGPT desktop app bundle, `~/.local/bin/codex`, `/opt/homebrew/bin/codex`, `/usr/local/bin/codex`.
- Reply: `rateLimits.primary` and `rateLimits.secondary`, each with `usedPercent`, `windowDurationMins` and `resetsAt` (Unix seconds). Use `windowDurationMins` for the label (see [SPEC.md](SPEC.md#window-labels)), not the slot name.
- Free resets come in the same reply: `rateLimitResetCredits.availableCount` (use this number for the count) and `credits[]` with `id`, `title`, `status` and `expiresAt` (Unix seconds or null). Show credits with `status` = `"available"`, the first expiry first.
- **Never** open `~/.codex/auth.json`. To see an account change, look only at its modification time.

### F. Codex free resets

- Call `account/rateLimitResetCredit/consume` with `creditId` and `idempotencyKey`. Make a new UUID for each attempt. Use the same key again only to retry the same attempt.
- Results include `reset`, `nothingToReset`, `noCredit` and `alreadyRedeemed` (see [SPEC.md](SPEC.md#8-free-resets)).
- After the call, do read E again. Do not calculate the new windows from the consume reply.
- This spends something of value. The app must ask for two clicks (see SPEC.md).

## Terms check

Checked on December 10, 2026, with a short read of the current public text. This is not legal advice. Read the terms again yourself.

**Anthropic.** Result: reads A and B are in a gray area. Read C is probably not permitted.

- The [Claude Code legal and compliance page](https://code.claude.com/docs/en/legal-and-compliance) says that OAuth sign-in "is intended exclusively for purchasers of Claude Free, Pro, Max, Ultra, Team, and Enterprise subscription plans and is designed to support ordinary use of Claude Code and other native Anthropic applications." It also says that developers may not "route requests through Free, Pro, Max, or Ultra plan credentials on behalf of their users" and "may not collect, store, or intermediate Claude.ai credentials or session tokens".
- The [Consumer Terms](https://www.anthropic.com/legal/consumer-terms) do not permit you to access the Services "through automated or non-human means, whether through a bot, script, or otherwise", except with an API key or where Anthropic explicitly permits it.
- What this means for the kit:
  - **A:** your own app reads your own usage with Claude Code's token, from your own Keychain. It sends no model requests and acts for no other person. The text does not name this case. It is automated access to an undocumented endpoint with a subscription token, so it is a gray area. Anthropic can stop it or call it a violation.
  - **B:** the same as A, and the request also identifies as Claude Code. That adds risk.
  - **C:** this is a model request with a subscription token from an app that is not Claude Code. The current text does not permit that. Do not use it unless Anthropic changes its rules.
  - **D:** a status-line script is a documented Claude Code feature. This is the safe option.
- Do not ship an app to other people that reads their Claude tokens. That is the "collect, store, or intermediate" case.

**OpenAI.** Result: reads E and F use a documented interface and are low risk.

- `account/rateLimits/read` and the reset-credit calls are in OpenAI's own app-server docs. The local Codex process does the sign-in and the calls.
- The [OpenAI Terms of Use](https://openai.com/policies/row-terms-of-use/) do not permit you to "automatically or programmatically extract data or Output", or to "circumvent any rate limits or restrictions". A documented client interface that shows your own limits is not scraping, and the widget does not change a limit. Do not poll more often than necessary, and do not use the widget to get around a limit.

Both companies change these pages. If a read stops or a term changes, remove that read from your build.
