# Legal notes

This is not legal advice. It lists the limits that this kit tries to stay inside. Read each provider's current terms yourself before you build on them, and again before you make anything public.

## Plan terms

- The widget reads your own usage from your own accounts on your own Mac. It sends no data to other persons.
- Anthropic: the current Claude Code docs say that Claude subscription sign-in (OAuth) is for Claude Code and Anthropic's own apps. The Consumer Terms do not permit access "through automated or non-human means" without an API key or explicit permission. The Claude reads in this kit use Claude Code's sign-in from your Keychain. The `/api/oauth/usage` read and the free-reset read are undocumented. The Haiku header read for setup-tokens sends a model request with a subscription token from an app that is not Claude Code, and the current text does not permit that. See [USAGE-SOURCES.md](USAGE-SOURCES.md#terms-check) for the full result.
- OpenAI: the Codex read uses `account/rateLimits/read` on `codex app-server`, which OpenAI documents. Codex does its own sign-in. The OpenAI Terms of Use do not permit you to "automatically or programmatically extract data or Output", or to "circumvent any rate limits". Use only the documented app-server calls, and do not use the widget to get around a limit.
- These terms change. Before you publish your build, read them again.

## Tokens and private data

- Never commit a token, a Keychain export, `~/.codex/auth.json`, or Claude Code's credentials JSON.
- The widget only reads tokens. It never refreshes, writes or sends them to a host other than the provider's own API.
- Screenshots show account names and emails. Remove them before you publish a screenshot. The pictures in this kit are mock drawings with generic names.

## Trademarks

- "Claude", "Claude Code" and "Anthropic" belong to Anthropic. "Codex", "ChatGPT" and "OpenAI" belong to OpenAI. This kit only refers to them. It is not affiliated with or endorsed by either company.
- Do not use their names or logos as your app's name or icon. If you show a provider icon in the pill, use a generic shape or obey the provider's brand rules.
- "HeadsUp" is the name of a private app. Give your build its own name.

## Other people's code

- This kit contains no code. The projects in [CREDITS.md](CREDITS.md) are references only.
- If your agent copies code from one of them, keep that project's license. MIT needs the copyright line and the license text. Apache-2.0 also needs any NOTICE file and a note on changed files. Do not copy GPL-3.0 code unless you release your app under the GPL.
