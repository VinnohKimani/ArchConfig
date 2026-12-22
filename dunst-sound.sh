#!/usr/bin/env bash
# Dunst notification sound handler
# Called by Dunst as: dunst-sound.sh appname summary body icon urgency

# ==============================================================================
# CUSTOMIZE YOUR NOTIFICATION SOUNDS HERE
# Point these to any .wav, .oga, .ogg, .flac, or .mp3 file.
#   - Custom sounds folder: ~/.local/share/sounds/custom/
#   - System sounds folder: /usr/share/sounds/freedesktop/stereo/
# ==============================================================================
SOUND_NORMAL="${HOME}/.local/share/sounds/custom/notify.wav"
SOUND_CRITICAL="${HOME}/.local/share/sounds/custom/critical.wav"
VOLUME="0.65" # 0.0 (mute) to 1.0 (full)

appname="${1:-}"
summary="${2:-}"
urgency="${5:-NORMAL}"

# Skip OSD keypress notifications (volume & screen/keyboard brightness) so holding keys stays silent
if [[ "$appname" == "HyDE Notify" ]] && [[ "$summary" =~ ^(Screen\ Brightness|Keyboard\ Brightness|Volume|Speaker|Microphone) ]]; then
    exit 0
fi

# Debounce burst notifications (prevent overlapping audio blasts within 250ms)
LOCK_FILE="/tmp/dunst_sound.lock"
exec 9>"$LOCK_FILE"
flock -n 9 || exit 0

sound_file="$SOUND_NORMAL"
if [[ "$urgency" == "CRITICAL" ]] && [[ -f "$SOUND_CRITICAL" ]]; then
    sound_file="$SOUND_CRITICAL"
fi

[ -f "$sound_file" ] || exit 0

if command -v pw-play >/dev/null 2>&1; then
    pw-play --volume="$VOLUME" "$sound_file" >/dev/null 2>&1 &
elif command -v paplay >/dev/null 2>&1; then
    paplay "$sound_file" >/dev/null 2>&1 &
fi

sleep 0.25
