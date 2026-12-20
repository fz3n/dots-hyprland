#!/usr/bin/bash
# Toggles screen recording with wf-recorder.
#   record.sh                       Stop a recording, or record a region chosen with slurp
#   record.sh --region "X,Y WxH"    Record that region
#   record.sh --fullscreen          Record the focused monitor
#   --sound                         Also record what the default output plays

CONFIG_FILE="${XDG_CONFIG_HOME:-$HOME/.config}/illogical-impulse/config.json"

if /usr/bin/pgrep -x wf-recorder > /dev/null; then
    /usr/bin/pkill -x wf-recorder
    /usr/bin/notify-send "Recording Stopped" "Stopped" -a 'Recorder'
    exit 0
fi

region=""
sound=false
fullscreen=false
while [[ $# -gt 0 ]]; do
    case "$1" in
        --region)
            if [[ -z "$2" ]]; then
                /usr/bin/notify-send "Recording cancelled" "No region specified for --region" -a 'Recorder'
                exit 1
            fi
            region="$2"
            shift 2
            ;;
        --sound) sound=true; shift ;;
        --fullscreen) fullscreen=true; shift ;;
        *) shift ;;
    esac
done

# "// empty" turns a missing or null key into an empty string instead of "null"
recording_dir=$(/usr/bin/jq -r '.screenRecord.savePath // empty' "$CONFIG_FILE" 2>/dev/null)
recording_dir="${recording_dir:-$HOME/Videos}"
/usr/bin/mkdir -p "$recording_dir"
file="$recording_dir/recording_$(/usr/bin/date '+%Y-%m-%d_%H.%M.%S').mp4"

args=(--pixel-format yuv420p -f "$file" -t)
if $fullscreen; then
    monitor=$(/usr/bin/hyprctl monitors -j | /usr/bin/jq -r '.[] | select(.focused) | .name')
    args+=(-o "$monitor")
else
    if [[ -z "$region" ]] && ! region=$(/usr/bin/slurp); then
        /usr/bin/notify-send "Recording cancelled" "Selection was cancelled" -a 'Recorder'
        exit 1
    fi
    args+=(--geometry "$region")
fi
if $sound; then
    # The monitor source of the default output, i.e. what you hear
    args+=(--audio="$(/usr/bin/pactl get-default-sink).monitor")
fi

/usr/bin/notify-send "Starting recording" "$(/usr/bin/basename "$file")" -a 'Recorder'
/usr/bin/wf-recorder "${args[@]}"
