#!/usr/bin/env bash
scrDir=$(dirname "$(realpath "$0")")
source "$scrDir/globalcontrol.sh"
use_swayosd=false
isNotify=${BRIGHTNESS_NOTIFY:-true}

DEVICE="smc::kbd_backlight"

print_error() {
    local cmd
    cmd=$(basename "$0")
    cat <<EOF
    "$cmd" <action> [step]
    ...valid actions are...
        i -- <i>ncrease brightness [+10%]
        d -- <d>ecrease brightness [-10%]

    Example:
        "$cmd" i 10    # Increase brightness by 10%
        "$cmd" d       # Decrease brightness by default step (10%)
EOF
}

send_notification() {
    local before="$1"
    local after="$2"
    local delta=$((after - before))
    local angle=$((((after + 2) / 5) * 5))
    [ "$angle" -lt 0 ] && angle=0
    [ "$angle" -gt 100 ] && angle=100
    local ico="$iconsDir/Wallbash-Icon/media/knob-$angle.svg"
    local state_text
    if [[ "$after" -eq 0 ]]; then
        state_text="Off (0%)"
    elif [[ "$delta" -gt 0 ]]; then
        state_text="${after}% (+${delta}%)"
    elif [[ "$delta" -lt 0 ]]; then
        state_text="${after}% (${delta}%)"
    else
        state_text="${after}%"
    fi
    [[ $isNotify == true ]] && notify-send -a "HyDE Notify" -r 6 -t 1500 -h int:value:"$after" -i "$ico" "Keyboard Brightness" "$state_text"
}

get_brightness() {
    brightnessctl --device="$DEVICE" -m | awk -F, '{gsub(/%/, "", $4); print $4}'
}

# Serialize rapid repeating keypresses so OSD progress bar & number stay in sync
exec 9>"/tmp/hyde_brightness_kbd.lock"
flock -w 1 9 || exit 0

step=${BRIGHTNESS_STEPS:-10}
step="${2:-$step}"

case $1 in
i | -i)
    before=$(get_brightness)
    if [[ "$before" -lt 10 ]]; then
        step=5
    fi
    brightnessctl --device="$DEVICE" set "+${step}%" >/dev/null
    after=$(get_brightness)
    send_notification "$before" "$after"
    ;;
d | -d)
    before=$(get_brightness)
    if [[ "$before" -le 10 ]]; then
        step=5
    fi
    if [[ "$before" -le "$step" ]]; then
        brightnessctl --device="$DEVICE" set 0% >/dev/null
    else
        brightnessctl --device="$DEVICE" set "${step}%-" >/dev/null
    fi
    after=$(get_brightness)
    send_notification "$before" "$after"
    ;;
*) print_error ;;
esac
