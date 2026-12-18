# Mac usage widget specification

Target macOS 14 or later. This brief guides the [custom build](CUSTOM.md). For the included source preview, see [setup](SETUP.md). The illustrations are mockups, not screenshots.

## Compact view

Use a black, borderless, nonactivating panel at status-bar level. Follow the display that contains the pointer while the panel is closed. Keep the panel on the same display while it is open. Do not steal keyboard focus on hover.

Use `NSScreen.safeAreaInsets.top`, `auxiliaryTopLeftArea` and `auxiliaryTopRightArea` to keep the camera clear. Place the Claude Code ring to the left and the Codex ring to the right. Without a notch, center a 22-point strip at the top of the display.

Each ring shows the highest current percentage used for its provider. Never add percentages across windows. Give each provider a consistent color. Use gray for unavailable data. Distinguish a known zero from missing data in the expanded view.

## Hover panel

Start at 420 points wide. Fit the panel to the available screen. Keep it open while the pointer moves from the pill to the controls. Support keyboard navigation and accessible names. Do not rely on color alone.

For each provider, show:

- Source name and reading age, or a short status such as **Off**, **Waiting for data** or **Unavailable**.
- Each reported window, percentage used, progress bar, local reset time and countdown. Label 300 minutes as **5h** and 10,080 minutes as **Week**. Use the reported duration for other windows.
- For Codex only, the optional extra reset count and earliest listed expiry in a separate read-only row. Do not infer a balance from ordinary reset times.

Include **Settings** and **Quit**. Settings can pause or resume only sources authorized by the user. Pausing clears the values and discards replies already in progress. Keep preferences in memory. Do not display prompts to take action on usage.

## Refresh and privacy

Follow [USAGE-SOURCES.md](USAGE-SOURCES.md). Keep readings in memory. Show no raw provider errors, account names or identifiers. Do not log input or send usage elsewhere.

Update countdowns locally. Remove each window at its reset time. If a refresh fails, mark earlier values as cached. Discard readings after 15 minutes without a fresh update. Never describe missing data as zero usage.

Session dots, chat history, account selection and automatic monitoring by an agent are out of scope.

## Acceptance checks

1. With both sources off, verify that the demo works offline and that sample values cannot appear as live readings.
2. Check the pill on displays with and without a notch. Check hover, keyboard controls, display changes and narrow screens.
3. Feed synthetic data through each adapter. Test zero, 100%, missing and malformed fields, reversed window order, stale readings, timeouts and reset boundaries.
4. Check an absent Codex reset count, an explicit zero, partial details and expired credits. Verify that no balance appears for Claude Code.
5. Pause each source during a read. Confirm old values stay cleared. Inspect output for private fields and verify that no polling continues after quit.
6. For approved live sources only, compare the same windows against the provider interfaces. Check whether each interface shows **used** or **remaining**. Record only pass, fail or not tested.
