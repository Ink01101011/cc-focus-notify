# focus-notify

Focus-aware desktop notifications for **Claude Code** on macOS & Linux.

It fires a notification **only when your terminal is not the frontmost app** — so a quick interactive turn while you're staring at the terminal stays silent, but a long task you walked away from pings you. Two events, two sounds:

- **Stop** → "Task finished" (default sound: `Glass`)
- **Notification** → "Needs your input" (default sound: `Basso`)

## Install

```bash
# add the marketplace (this repo)
/plugin marketplace add <your-gh-user>/cc-focus-notify

# install the plugin
/plugin install focus-notify@focus-notify-marketplace
```

That's it — hooks register automatically. No `settings.json` editing.

## Requirements

- **macOS**: works out of the box via `osascript`. For nicer icons/subtitles, `brew install terminal-notifier` (optional — the script falls back to `osascript` if it's missing).
- **Linux (X11)**: needs `notify-send` (usually in `libnotify-bin`). Focus detection uses `xdotool` if present; without it, notifications still fire.

> macOS first run: you'll get a permission prompt — choose **Allow**. If nothing shows, check System Settings → Notifications and enable your terminal app (and `terminal-notifier`).

## Configuration

All optional, via environment variables:

| Variable | Default | Purpose |
|---|---|---|
| `FOCUS_NOTIFY_TERMS` | `Ghostty iTerm2 Terminal Code Warp kitty Alacritty WezTerm` | App names treated as "your terminal" (focus = silent) |
| `FOCUS_NOTIFY_FORCE` | `0` | Set `1` to always notify, ignore focus |
| `FOCUS_NOTIFY_SOUND_STOP` | `Glass` | macOS sound for task-done |
| `FOCUS_NOTIFY_SOUND_NOTIF` | `Basso` | macOS sound for needs-input |

Example — you use Ghostty only and want a different done sound:

```bash
export FOCUS_NOTIFY_TERMS="Ghostty"
export FOCUS_NOTIFY_SOUND_STOP="Hero"
```

The **Stop** notification also tries to show the last line of Claude's reply (needs `jq`); falls back to "Task finished".

## How it works

A `Stop` hook and a `Notification` hook each call `scripts/notify.sh`, which asks the OS for the frontmost app and bails out silently if it's your terminal. Hooks are deterministic — they run every time the event fires, unlike prompting Claude to call a tool.

## License

MIT
