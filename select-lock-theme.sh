#!/usr/bin/env bash
# select-lock-theme.sh — Standalone Rofi picker for Hyprlock themes

set -euo pipefail

LAYOUTS_DIR="$HOME/.config/hypr/hyprlock"
THEME_CONF="$LAYOUTS_DIR/theme.conf"
HYPRLOCK_CONF="$HOME/.config/hypr/hyprlock.conf"

if [[ ! -d "$LAYOUTS_DIR" ]]; then
    notify-send -a "Lock Screen" "Error" "Directory $LAYOUTS_DIR not found"
    exit 1
fi

mapfile -t files < <(find "$LAYOUTS_DIR" -maxdepth 1 -name "*.conf" ! -name "theme.conf" -printf "%f\n" | sort)

if [[ ${#files[@]} -eq 0 ]]; then
    notify-send -a "Lock Screen" "No themes found" "No .conf files in $LAYOUTS_DIR"
    exit 1
fi

# Strip .conf for cleaner menu presentation
declare -A map
options=""
for f in "${files[@]}"; do
    name="${f%.conf}"
    map["$name"]="$f"
    options+="$name\n"
done

chosen=$(echo -e "$options" | sed '/^$/d' | rofi -dmenu -p "Select Lock Screen Theme" -lines 8)

if [[ -n "$chosen" && -v "map[$chosen]" ]]; then
    filename="${map[$chosen]}"
    echo "source = ./$filename" > "$THEME_CONF"
    
    # Also update $LAYOUT_PATH in hyprlock.conf if present
    if [[ -f "$HYPRLOCK_CONF" ]]; then
        sed -i "s|^\$LAYOUT_PATH=.*|\$LAYOUT_PATH=$LAYOUTS_DIR/$filename|" "$HYPRLOCK_CONF"
    fi
    
    notify-send -a "Lock Screen" -i "security-high" "Theme Applied" "Active layout: $chosen"
fi
