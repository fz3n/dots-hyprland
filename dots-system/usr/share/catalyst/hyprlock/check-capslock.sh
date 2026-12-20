#!/usr/bin/bash
# Prints a warning while Caps Lock is on for the main keyboard (hyprlock label, polled).

caps=$(/usr/bin/hyprctl devices -j | /usr/bin/jq -r 'first(.keyboards[] | select(.main)) | .capsLock')

if [[ "$caps" == "true" ]]; then
    echo "Caps Lock active"
else
    echo ""
fi
