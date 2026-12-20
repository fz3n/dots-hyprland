#!/usr/bin/bash
# Prints the battery level for the hyprlock label, e.g. "(+) 80%" or "80% remaining".
# Prints an empty line when there is no battery.

for battery in /sys/class/power_supply/BAT*; do
    [[ -f "$battery/capacity" ]] || continue
    read -r capacity < "$battery/capacity"
    read -r status < "$battery/status"
    if [[ "$status" == "Charging" ]]; then
        echo "(+) ${capacity}%"
    else
        echo "${capacity}% remaining"
    fi
    exit 0
done

echo ""
