-- put former exec-once commands inside the func and former exec commands outside
hl.on("hyprland.start", function ()

    -- Bar, wallpaper
    hl.exec_cmd("/usr/share/illogical-impulse/hypr/start_geoclue_agent.sh")
    hl.exec_cmd("/usr/bin/qs -p /usr/share/quickshell/ii")
    hl.exec_cmd("/usr/share/quickshell/ii/scripts/colors/restore_video_wallpaper.sh")

    -- Core components (authentication, lock screen, notification daemon)
    hl.exec_cmd("/usr/bin/gnome-keyring-daemon --start --components=secrets")
    hl.exec_cmd("/usr/bin/hypridle")
    hl.exec_cmd("/usr/bin/dbus-update-activation-environment --all")
    hl.exec_cmd("/usr/bin/sleep 1 && /usr/bin/dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP") -- Some fix idk

    -- Audio
    hl.exec_cmd("/usr/bin/easyeffects --hide-window --service-mode")

    -- Clipboard: history
    --hl.exec_cmd("/usr/bin/wl-paste --watch /usr/bin/cliphist store")
    hl.exec_cmd("/usr/bin/wl-paste --type text --watch /usr/bin/bash -c '/usr/bin/cliphist store && /usr/bin/qs -p /usr/share/quickshell/ii ipc call cliphistService update'")
    hl.exec_cmd("/usr/bin/wl-paste --type image --watch /usr/bin/bash -c '/usr/bin/cliphist store && /usr/bin/qs -p /usr/share/quickshell/ii ipc call cliphistService update'")

    -- Cursor
    hl.exec_cmd("/usr/bin/hyprctl setcursor Bibata-Modern-Classic 24")
end)
