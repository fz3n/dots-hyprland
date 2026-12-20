# Auto start Hyprland on tty1
if test -z "$DISPLAY" ;and test "$XDG_VTNR" -eq 1
    /usr/bin/mkdir -p ~/.cache
    exec /usr/bin/start-hyprland > ~/.cache/hyprland.log 2>&1
end
