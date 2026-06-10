#!/usr/bin/env bash
#
# focus-notify — desktop notification for Claude Code, but only when your
# terminal is NOT the frontmost app.
#
# Usage (called by hooks): notify.sh <event>
#   event = "stop"          -> task finished
#   event = "notification"  -> Claude needs your input / permission
#
# Config via env vars (override in your shell rc or plugin settings):
#   FOCUS_NOTIFY_TERMS  : space-separated app names treated as "your terminal"
#                         default: "Ghostty iTerm2 Terminal Code Warp kitty Alacritty WezTerm"
#   FOCUS_NOTIFY_FORCE  : set to "1" to always notify, ignoring focus
#   FOCUS_NOTIFY_SOUND_STOP / FOCUS_NOTIFY_SOUND_NOTIF : override sounds (macOS)

set -euo pipefail

EVENT="${1:-stop}"

# --- read hook stdin (transcript_path etc.); tolerate missing jq -------------
INPUT="$(cat 2>/dev/null || true)"

# project / workspace name for the title
DIR_NAME="$(basename "$(pwd)")"

# --- decide message + sound per event ----------------------------------------
if [ "$EVENT" = "notification" ]; then
  TITLE="Claude Code · ${DIR_NAME}"
  MESSAGE="Needs your input"
  MAC_SOUND="${FOCUS_NOTIFY_SOUND_NOTIF:-Basso}"
else
  TITLE="Claude Code · ${DIR_NAME}"
  MESSAGE="Task finished"
  MAC_SOUND="${FOCUS_NOTIFY_SOUND_STOP:-Glass}"
  # Try to enrich "Task finished" with the last assistant line from transcript.
  if command -v jq >/dev/null 2>&1 && [ -n "$INPUT" ]; then
    TP="$(printf '%s' "$INPUT" | jq -r '.transcript_path // empty' 2>/dev/null || true)"
    if [ -n "$TP" ] && [ -f "$TP" ]; then
      LAST="$(tail -n 20 "$TP" \
        | jq -r 'select(.message.role=="assistant") | .message.content[]? | select(.type=="text") | .text' 2>/dev/null \
        | tail -n 1 | tr '\n' ' ' | cut -c1-80 || true)"
      [ -n "${LAST:-}" ] && MESSAGE="$LAST"
    fi
  fi
fi

OS="$(uname -s)"

# --- focus check -------------------------------------------------------------
is_terminal_focused() {
  [ "${FOCUS_NOTIFY_FORCE:-0}" = "1" ] && return 1  # forced -> treat as "not focused"

  local terms="${FOCUS_NOTIFY_TERMS:-Ghostty iTerm2 Terminal Code Warp kitty Alacritty WezTerm}"

  if [ "$OS" = "Darwin" ]; then
    local front
    front="$(osascript -e 'tell application "System Events" to name of first application process whose frontmost is true' 2>/dev/null || true)"
    for t in $terms; do
      [ "$front" = "$t" ] && return 0
    done
    return 1
  fi

  # Linux (X11): try xdotool, else assume not focused so notif still fires.
  if command -v xdotool >/dev/null 2>&1; then
    local wname
    wname="$(xdotool getactivewindow getwindowname 2>/dev/null || true)"
    for t in $terms; do
      case "$wname" in *"$t"*) return 0 ;; esac
    done
  fi
  return 1
}

# --- send -------------------------------------------------------------------
send_mac() {
  if command -v terminal-notifier >/dev/null 2>&1; then
    terminal-notifier -title "$TITLE" -message "$MESSAGE" -sound "$MAC_SOUND" >/dev/null 2>&1 || true
  else
    # escape double quotes for osascript
    local m="${MESSAGE//\"/\\\"}" tt="${TITLE//\"/\\\"}"
    osascript -e "display notification \"$m\" with title \"$tt\" sound name \"$MAC_SOUND\"" >/dev/null 2>&1 || true
  fi
}

send_linux() {
  command -v notify-send >/dev/null 2>&1 && notify-send "$TITLE" "$MESSAGE" || true
}

if is_terminal_focused; then
  exit 0  # you're looking at the terminal — stay quiet
fi

case "$OS" in
  Darwin) send_mac ;;
  Linux)  send_linux ;;
esac

exit 0
