# Spec: the pill and the panel

This spec tells what the widget does and how it looks. It does not tell how to write the code. [PROMPT.md](PROMPT.md) refers to it. Change the numbers to the values that you like.

## 1. Where the pill is

- The pill is at the top centre of the display that holds the pointer. The app checks the pointer's display two times each second. The pill moves only when the pointer goes to a different display. It does not move while the panel is open or while Settings shows.
- The window is a borderless panel that does not take focus. It is at status-bar level, it shows on all Spaces and over full-screen apps, and it is not in the window cycle. The panel accepts the first click and reports hover, because the app is never the active app.
- The app has no Dock icon (`LSUIElement`). It starts at login.

### Camera notch

- If the display has a notch (`NSScreen.safeAreaInsets.top > 0`), use `auxiliaryTopLeftArea` and `auxiliaryTopRightArea` to find the two sides of the notch. The bar height is the safe-area inset.
- Claude is on the left of the notch. Codex is on the right. Each side grows on its own. Align the gap with the notch itself, because the two sides can have different widths.
- Without a notch, the pill is a 22 pt bar.

## 2. States

| State | What shows | When |
| --- | --- | --- |
| Resting | One ring for each provider: Claude at the far left, Codex at the far right | Always, when nothing else shows |
| No data | A grey ring. Hover shows the cause, for example "Claude Code isn't signed in". | Before the first good read, or when no read was ever good |
| Banner | One line of text below or in the bar for 6 seconds, then the bar goes back to resting | A reminder or a result (see section 7 and section 8) |
| Sticky banner | The same line, but it stays until you hover | A reminder in the last day before a deadline |
| Expanded | The panel (section 4) | While the pointer is on the pill |

## 3. The rings

- Each ring shows the **tightest window**: the window with the highest percent used for that provider.
- Colours:

| Used | Colour |
| --- | --- |
| under 60% | green |
| 60% to 84% | amber |
| 85% and more | red |
| no data | grey |

- Hover on a ring shows a short tooltip with the numbers for each window.
- Click on a ring opens the provider's usage page: `https://claude.ai/settings/usage` or `https://chatgpt.com/settings/usage`.
- Right-click on the pill shows a menu: Refresh, Claude usage page, Codex usage page, Settings…, Quit.

## 4. The panel

The panel opens on hover. Its width starts at 420 pt. An optional "wider panel" setting for each display uses 24% of the usable width, from 420 pt to 500 pt. The panel measures its text and grows only as much as necessary. On a very narrow display, text wraps and does not clip.

Order, from top to bottom:

1. A **USAGE** header. On the right of the header, the Claude account switch (section 5). The switch shows only with two or more Claude accounts.
2. One section for each provider (Claude first, then Codex). Each section has:
   - The provider name (and the account name for Claude with more than one account).
   - One row for each window: label, a meter bar, the percent used, the reset time and a countdown.
   - Claude can also have model-specific weekly limits. Show each one as a row with the model name.
   - The free resets line, if the provider has free resets (section 8).
3. **USE IT BEFORE IT RESETS**: the list of deadlines in the next day (section 7). This shows only when the list has items. The countdowns in this list are amber.
4. A footer: Settings…, Refresh, Quit.

The meter bar uses the same three colours as the rings.

Click on a provider name, a meter or a reset time opens that provider's usage page.

## 5. The Claude account switch: 1 · 2 · Both · Total

The app can show more than one Claude account.

- Account 1 is always Claude Code's own sign-in.
- Accounts 2 to 9 are extra tokens that you put in the app's own Keychain service, one item for each account. The Keychain item's label is the account name that the panel shows. To remove an account, delete its Keychain item. The app reads these items at each usage poll.
- With one Claude account, the switch does not show and nothing in this section applies.

The switch has these positions, in this click order: one position for each account (`1`, `2`, …), then `Both`, then `Total`.

| Position | Panel | Claude ring on the pill |
| --- | --- | --- |
| `1`, `2`, … | Only that account's rows | That account's tightest window |
| `Both` (default) | One section for each account | The **hottest** account: the account with the highest 5-hour use. The tooltip names that account and lists all accounts. |
| `Total` | One section named "All Claude" | The Total's tightest window |

**Total** gives, for each window:

- **used %** = the average of the accounts' used %. Each account counts the same, whatever its plan size. The average tells you how much of the combined capacity is gone.
- **reset** = the first (earliest) reset of the accounts. This tells you when some capacity comes back.
- **free resets** = the sum of the accounts' free resets.

Show this formula in the tooltip of the `Total` position.

The app saves the selected position. If the saved position is an account that is gone, use `Both`.

## 6. Windows, labels and reset times

### Window labels

| Window length | Label |
| --- | --- |
| 300 minutes | `5h` |
| 10080 minutes | `Week` |
| a whole number of days | `Nd` |
| a whole number of hours | `Nh` |
| other | `Nm` |

- Always show the 5-hour window first, whichever slot it comes in.
- Some plans have no 5-hour window. Then show only the weekly window.

### Reset time

| Reset is | Format (24-hour) | Example |
| --- | --- | --- |
| today | time | `15:40` |
| in the next 6 days | weekday and time | `Thu 09:00` |
| later | weekday, month, day and time | `Mon Dec 14 09:00` |

- Use the system 12-hour or 24-hour setting.
- The countdown after the time uses the two largest units: `12m`, `1h 12m`, `2d 4h`.
- By default the reset details are on the same line as the meter. A setting moves them to a second line.

## 7. Reminders: use it before it resets

Plan limits do not roll over. Capacity that you do not use is gone at the reset, and a free reset that you do not use expires. The app shows each reminder one time only. It keeps the keys of the reminders that it showed (the last 200).

| Condition | When the reminder shows | Sticky |
| --- | --- | --- |
| A weekly window resets in less than 1 day and at least 20% is not used | At 1 day and at 3 hours before the reset | Yes |
| A free reset expires and it is not used | At 3 days, 1 day and 3 hours before it expires | Yes, in the last day |
| A window with 50% or more used resets in 15 minutes | 15 minutes before the reset ("capacity comes back") | No |

A "weekly window" has the label `Week` or a label that ends in `d`. Key a Claude free reset by its id and its expiry time, so a changed deadline gets new reminders.

## 8. Free resets

Some plans give free limit resets. Treat the two providers differently.

**Codex**

- Show the number of available resets and the first expiry: "Free resets: 2 available · first expires Fri 23:59". Hover on the number lists each reset with its own expiry.
- A **Use reset** button that needs two clicks. After click one, the button is red and tells the percent used now. Click two, in 5 seconds or less, sends the request. After 5 seconds with no click two, the button goes back to normal.
- Send one request at a time. Show a banner for each result:

| Result | Banner |
| --- | --- |
| reset | The limit is reset |
| nothing to reset | Nothing to reset. Your free reset was kept. |
| no credit | No free reset is available |
| already redeemed | The limit is reset (count it as a success) |
| no answer | No answer. Nothing was spent. |

- Then read the usage again.

**Claude**

- Show the free resets if the read gives them (see [USAGE-SOURCES.md](USAGE-SOURCES.md)). A reset that clears the weekly window is a "Full reset". Other resets are "Partial reset".
- **Never** spend a Claude reset from the app. Its "Use reset ↗" button opens `https://claude.ai/settings/usage`, where Claude asks you to confirm.

## 9. Timing and errors

- Read usage every 5 minutes.
- Each minute: update the countdowns, do the reminder checks, look for an account change, and read a provider again just after one of its windows resets.
- Claude reads: one at a time and not more than one each minute. Claude Code uses the same rate limit. After HTTP 429, wait 2, then 4, then 6 poll intervals, or longer if `Retry-After` asks for it. Accept `Retry-After` as seconds or as a date. Wait 6 hours at most.
- A read that fails keeps the last good numbers. Hover shows the error.
- Account change: keep a fingerprint of the Claude token and the modification time of `~/.codex/auth.json`. Do not open that file. When one changes, remove that provider's numbers and read again in one minute.

### Error text

| Cause | Text | What the user does |
| --- | --- | --- |
| No Claude sign-in | Claude Code isn't signed in | Run `claude` and sign in, then Refresh |
| Token expired | Claude sign-in expired | Use Claude Code one time. It refreshes its own sign-in. |
| Extra account with no item | Account 2: no token in Keychain | Add the Keychain item |
| No Codex binary | Codex not found | Install the Codex CLI or the ChatGPT desktop app |
| No Codex answer | Codex usage unavailable | Open Codex one time to finish sign-in, then Refresh |

## 10. Settings

Settings opens from the footer or from the right-click menu. Changes apply immediately and stay on this Mac.

- Reset details on a second line.
- For each display: a compact resting bar (smaller gaps and edge space; the panel keeps normal spacing) and a wider panel.
- Show or hide each provider.

## 11. Out of scope

HeadsUp also shows one dot for each open Claude Code or Codex session (green: needs you, red: working, grey: idle). This kit does not specify that part. If you want it, look at the projects in [CREDITS.md](CREDITS.md).
