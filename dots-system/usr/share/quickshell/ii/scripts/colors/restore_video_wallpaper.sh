#!/usr/bin/bash
# Plays the video wallpaper chosen in the shell, if there is one.
# switchwall.sh writes the video's path to $VIDEO_WALLPAPER_FILE; this script only reads it.

XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"
VIDEO_WALLPAPER_FILE="$XDG_STATE_HOME/quickshell/user/video_wallpaper"
VIDEO_OPTS="no-audio loop hwdec=auto scale=bilinear interpolation=no video-sync=display-resample panscan=1.0 video-scale-x=1.0 video-scale-y=1.0 video-align-x=0.5 video-align-y=0.5 load-scripts=no"

[[ -f "$VIDEO_WALLPAPER_FILE" ]] || exit 0
video_path="$(/usr/bin/head -n 1 "$VIDEO_WALLPAPER_FILE")"
[[ -f "$video_path" ]] || exit 0

/usr/bin/pkill -f -9 mpvpaper

for monitor in $(/usr/bin/hyprctl monitors -j | /usr/bin/jq -r '.[] | .name'); do
    /usr/bin/mpvpaper -o "$VIDEO_OPTS" "$monitor" "$video_path" &
    /usr/bin/sleep 0.1
done
