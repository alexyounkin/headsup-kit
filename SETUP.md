# Set up Window Meter

**Source preview for macOS.** The offline tests use synthetic data and a fake CLI. Live provider readings, Intel support and on-screen behavior across displays are not verified.

## 1. Build locally

Use macOS 14 or later. In Terminal, check `sw_vers -productVersion` and `xcrun swiftc --version`. If the compiler is missing, install Apple’s Command Line Tools with `xcode-select --install`. Follow Apple’s prompts.

Download the source ZIP and expand it in a new folder. In Terminal, type `cd `, drag the expanded folder into the window and press Return. Review [setup.sh](setup.sh), [build.sh](build.sh) and [run.sh](run.sh), then run:

```sh
sh setup.sh
```

The script compiles for this Mac, applies an ad hoc signature, and tests synthetic data with a fake CLI. It does not install the app or connect to a provider. Look for `Passed:` and `Built:`. Each build gets its own folder.

## 2. Try the demo

Open the image printed after `Preview:` to inspect the sample panel. Copy the `Try offline:` command at the end of setup. In all examples below, replace `stage.XXXXXXXX` with the actual stage name from that command. Run from the kit folder:

```sh
sh run.sh stage.XXXXXXXX demo
```

Hover over the rings at the top of the screen. The panel shows synthetic values. Select **Quit** before changing modes. Run only one copy at a time. If macOS blocks the app, stop. Do not disable Gatekeeper or remove quarantine flags.

## 3. Choose a source

Both sources are off by default. Opening the app directly without arguments shows two gray rings. Review [data flow and limitations](USAGE-SOURCES.md) first. Keep the app at a stable location while a status-line command refers to it. Do not point the command at a shared or untrusted folder.

### Claude Code only

Open the widget with its local receiver enabled:

```sh
sh run.sh stage.XXXXXXXX claude
```

**Optional, user-controlled change:** Follow the [official status-line guide](https://code.claude.com/docs/en/statusline). If you already use a status line, stop. This setup does not combine commands. Do not replace your current command or settings file.

If you have no status line, add **only** this field inside your settings object. Replace `/ABSOLUTE/PATH` with the absolute path to the folder containing the app. Keep the escaped quotes. Use a path without shell metacharacters.

```json
{
  "statusLine": {
    "type": "command",
    "command": "\"/ABSOLUTE/PATH/Window Meter.app/Contents/MacOS/WindowMeter\" --status-line"
  }
}
```

After your next normal Claude Code reply, compare the status line with the panel. The helper prints only the available windows and percentages. No data appears until Claude Code supplies the fields. The app does not send prompts to obtain usage.

### Codex only

Use a trusted native Codex CLI you already installed and signed into. Supply its absolute executable path, not a shell command or alias. The CLI can use the default sign-in, contact OpenAI and write local logs. It runs from `/` with a minimal environment. Skip this source if you depend on a custom profile or cannot allow local logs.

```sh
sh run.sh stage.XXXXXXXX codex "/ABSOLUTE/PATH/TO/codex"
```

Compare the panel with the limits in Codex. If Codex also reports extra resets, check the separate read-only count and earliest listed expiry. No row means no current count was provided. If the read fails, check the CLI path, current sign-in and app-server support in Codex itself. Never paste credentials into the widget.

### Both

Only after opting in separately to both sources, launch one instance:

```sh
sh run.sh stage.XXXXXXXX both "/ABSOLUTE/PATH/TO/codex"
```

The command-line choices last until you quit. Launch again with the same options when needed. No login item, Accessibility, screen recording or notification permission is required.

## 4. Adjust settings

Hover and select **Settings** to keep the panel open. Use **Done** to return. Only sources authorized at launch are available. Switching a source off clears its readings. A Codex request already in progress can finish, but its result is discarded. Switching it back on respects the five-minute interval. Claude Code can still run its configured status command while the receiver is off. Remove the field to stop the command.

You can practice in demo mode without connecting accounts. Changes are not saved after quit.

**Weekly pace** and **Local status file** start off. **On pace** means the share used is no greater than the share of the week elapsed at the last reading. **Pace · Out ~Sun 7:22 PM** is an example of when you would run out at the same average rate. **Under pace · ~35% unused at reset** appears from one day into the week when at least 20% would be left over at that rate. Hover it for the multiple of that rate, rounded down, that would use the rest of the week’s limit by the reset. The estimate assumes steady use from one week before reset. It changes with new readings, not with the countdown.

The [status file](ROUTING.md#optional-local-snapshot) is unavailable in demo mode. In normal mode it uses an owner-only folder (700) and file (600). Use one instance. Switching it off or quitting normally removes the file. If you see a permissions error or the app stops unexpectedly, quit all instances and check `~/Library/Application Support/Window Meter/status.json`. Delete only that file if it remains. Do not relax folder permissions.

## Remove

1. Remove only the `statusLine` field you added, if it still points to Window Meter. Do this before moving or deleting the app.
2. Hover over the pill and select **Quit**. This stops polling. The empty local pipe may remain in the system temporary folder. It stores no readings.
3. Move the generated `build` folder and any app copy you made to the Trash. Keep the kit only if you want to build again.
