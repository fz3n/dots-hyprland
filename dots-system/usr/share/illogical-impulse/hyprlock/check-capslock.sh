#!/bin/env bash

MAIN_KB_CAPS=$(/usr/bin/hyprctl devices | /usr/bin/grep -B 6 "main: yes" | /usr/bin/grep "capsLock" | /usr/bin/head -1 | /usr/bin/awk '{print $2}')

if [ "$MAIN_KB_CAPS" = "yes" ]; then
    echo "Caps Lock active"
else
    echo ""
fi
