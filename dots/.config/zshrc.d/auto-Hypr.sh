# Auto start Hyprland on tty1
if [ -z "$DISPLAY" ] && [ "$XDG_VTNR" -eq 1 ]; then
  /usr/bin/mkdir -p ~/.cache
  exec /usr/bin/start-hyprland > ~/.cache/hyprland.log 2>&1
fi
