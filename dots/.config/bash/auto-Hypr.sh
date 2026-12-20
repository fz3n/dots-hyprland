# Auto start Hyprland on tty1.
# Sourced from ~/.bash_profile (the installer adds the source line).
if [ -z "$DISPLAY" ] && [ "$XDG_VTNR" = 1 ]; then
  /usr/bin/mkdir -p ~/.cache
  exec /usr/bin/start-hyprland > ~/.cache/hyprland.log 2>&1
fi
