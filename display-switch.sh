#!/usr/bin/env bash
# display-switch.sh — Quick display projection & monitor mode selector (Super + P)
# Handles mirroring, extending, laptop-only, and external-only for projectors & TVs.
# Compatible with Hyprland 0.57+ Lua syntax and legacy dispatchers.

set -euo pipefail

# Find all external connected displays
EXTERNAL_MONITORS=()
for f in /sys/class/drm/card*-*/status; do
    if [[ -f "$f" && $(cat "$f" 2>/dev/null) == "connected" ]]; then
        conn=$(basename "$(dirname "$f")")
        name=${conn#*-}
        if [[ "$name" != "eDP-1" ]]; then
            EXTERNAL_MONITORS+=("$name")
        fi
    fi
done

notify() {
    notify-send -a "Display Mode" -i "video-display" "$1" "$2" 2>/dev/null || true
}

apply_monitor() {
    local lua_code="$1"
    hyprctl eval "$lua_code" >/dev/null 2>&1 || true
}

if [[ ${#EXTERNAL_MONITORS[@]} -eq 0 ]]; then
    choice=$(printf "Open Display Settings (nwg-displays)\nCancel" | rofi -dmenu -p "No External Monitor Detected" -lines 2)
    if [[ "$choice" == *"nwg-displays"* ]]; then
        nwg-displays &
    fi
    exit 0
fi

EXT="${EXTERNAL_MONITORS[0]}"

OPTIONS="󰍹  Mirror Screen (Clone to $EXT)\n󰍺  Extend Desktop (Dual Monitors)\n󰍹  Laptop Screen Only (Disable $EXT)\n󰍺  External Screen Only (Disable Laptop)\n  Display Settings (nwg-displays)"

CHOICE=$(echo -e "$OPTIONS" | rofi -dmenu -p "Display Configuration ($EXT)" -lines 5)

case "$CHOICE" in
    *"Mirror Screen"*)
        apply_monitor 'hl.monitor({ output = "eDP-1", mode = "2560x1600@60", position = "0x0", scale = 1.6 })'
        apply_monitor "hl.monitor({ output = \"$EXT\", mode = \"preferred\", position = \"auto\", scale = 1, mirror = \"eDP-1\" })"
        notify "Mirror Mode Activated" "Display cloned to $EXT"
        ;;
    *"Extend Desktop"*)
        apply_monitor 'hl.monitor({ output = "eDP-1", mode = "2560x1600@60", position = "0x0", scale = 1.6 })'
        apply_monitor "hl.monitor({ output = \"$EXT\", mode = \"preferred\", position = \"auto\", scale = 1 })"
        notify "Extend Mode Activated" "Desktop extended to $EXT"
        ;;
    *"Laptop Screen Only"*)
        apply_monitor "hl.monitor({ output = \"$EXT\", enabled = false })"
        apply_monitor 'hl.monitor({ output = "eDP-1", mode = "2560x1600@60", position = "0x0", scale = 1.6 })'
        notify "Laptop Only" "External monitor $EXT disabled"
        ;;
    *"External Screen Only"*)
        apply_monitor "hl.monitor({ output = \"$EXT\", mode = \"preferred\", position = \"0x0\", scale = 1 })"
        apply_monitor 'hl.monitor({ output = "eDP-1", enabled = false })'
        notify "External Screen Only" "Laptop display disabled, using $EXT"
        ;;
    *"Display Settings"*)
        nwg-displays &
        ;;
    *)
        exit 0
        ;;
esac
