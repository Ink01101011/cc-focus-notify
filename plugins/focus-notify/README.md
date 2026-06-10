# focus-notify

Focus-aware desktop notifications for **Claude Code** on macOS, Linux & Windows.

It fires a notification **only when your terminal is not the frontmost app** — so a quick interactive turn while you're staring at the terminal stays silent, but a long task you walked away from pings you. Three kinds, each with its own message and sound:

- **finished** → "Task finished" (default sound: `Glass`) — the Stop hook
- **approve** → "Needs your approval" (default sound: `Funk`) — Claude needs permission
- **question** → "Waiting for your input" (default sound: `Submarine`) — Claude is idle waiting on you

`approve` vs `question` is derived from the `Notification` hook's `message` (anything mentioning *permission* → approve, otherwise → question).

## Click to focus

Clicking a notification brings the originating terminal back to the front.

- **macOS**: requires `terminal-notifier` — the built-in `osascript` notification can't carry a click action. The target terminal is taken from `$__CFBundleIdentifier` (or mapped from `$TERM_PROGRAM`). Without `terminal-notifier`, notifications still show but aren't clickable, and a **one-time hint** notification reminds you to install it (silence with `FOCUS_NOTIFY_NO_HINT=1`).
- **Linux**: best-effort via `notify-send --action` + `xdotool` (depends on your notification daemon supporting actions).
- **Windows**: not supported — clickable toast activation needs a registered COM activator, which a script can't provide. The three kinds still show.

## Install

```bash
# add the marketplace (this repo)
/plugin marketplace add <your-gh-user>/cc-focus-notify

# install the plugin
/plugin install focus-notify@focus-notify-marketplace
```

That's it — hooks register automatically. No `settings.json` editing.

## Requirements

- **macOS**: works out of the box via `osascript`. For nicer icons/subtitles **and click-to-focus**, `brew install terminal-notifier` (optional — the script falls back to `osascript`, which notifies but isn't clickable, if it's missing).
- **Linux (X11)**: needs `notify-send` (usually in `libnotify-bin`). Focus detection uses `xdotool` if present; without it, notifications still fire.
- **Windows (Git Bash)**: works out of the box via built-in PowerShell — no install. Shows a native toast (Windows.UI.Notifications) and falls back to a balloon tip if toasts are unavailable. Focus detection asks PowerShell for the frontmost window's **process** name. Run from a Git Bash shell (`uname -s` reports `MINGW*`/`MSYS*`/`CYGWIN*`); WSL is not covered.

> macOS first run: you'll get a permission prompt — choose **Allow**. If nothing shows, check System Settings → Notifications and enable your terminal app (and `terminal-notifier`).

## Configuration

All optional, via environment variables:

| Variable | Default | Purpose |
|---|---|---|
| `FOCUS_NOTIFY_TERMS` | `Ghostty iTerm2 Terminal Code Warp kitty Alacritty WezTerm` | macOS/Linux **app** names treated as "your terminal" (focus = silent) |
| `FOCUS_NOTIFY_TERMS_WIN` | `WindowsTerminal mintty Code cmd powershell pwsh conhost wezterm-gui alacritty` | Windows **process** names treated as "your terminal" (focus = silent) |
| `FOCUS_NOTIFY_FORCE` | `0` | Set `1` to always notify, ignore focus |
| `FOCUS_NOTIFY_SOUND_FINISHED` | `Glass` | macOS sound for **finished** |
| `FOCUS_NOTIFY_SOUND_APPROVE` | `Funk` | macOS sound for **approve** |
| `FOCUS_NOTIFY_SOUND_QUESTION` | `Submarine` | macOS sound for **question** |
| `FOCUS_NOTIFY_BUNDLE_ID` | `$__CFBundleIdentifier` | macOS bundle id to focus on click (auto-detected; override if detection is wrong) |
| `FOCUS_NOTIFY_NO_HINT` | `0` | Set `1` to silence the one-time "install terminal-notifier" hint (macOS) |

Legacy aliases still honored: `FOCUS_NOTIFY_SOUND_STOP` → finished, `FOCUS_NOTIFY_SOUND_NOTIF` → approve + question.

Example — you use Ghostty only and want a different done sound:

```bash
export FOCUS_NOTIFY_TERMS="Ghostty"
export FOCUS_NOTIFY_SOUND_FINISHED="Hero"
```

The **finished** notification also tries to show the last line of Claude's reply (needs `jq`); falls back to "Task finished".

## How it works

A `Stop` hook and a `Notification` hook each call `scripts/notify.sh`, which asks the OS for the frontmost app and bails out silently if it's your terminal. Hooks are deterministic — they run every time the event fires, unlike prompting Claude to call a tool.

## License

MIT
