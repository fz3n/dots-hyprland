#!/usr/bin/bash
# Sets the wallpaper and/or regenerates the color scheme.
#
#   switchwall.sh [--image] <path>   Use this image or video as the wallpaper
#   switchwall.sh                    Pick a wallpaper with a file dialog
#   --noswitch                       Keep the current wallpaper, only regenerate colors
#   --mode dark|light                Color scheme mode
#   --type <scheme-type>|auto        Material scheme type (default: from config)
#   --color [#rrggbb|clear]          Accent color; with no value, pick one from the screen
#
# This script never edits config.json, which the shell owns. Values for the shell to
# save are printed as "@set<TAB><key><TAB><value>" lines, which the Wallpapers service
# reads and applies.

XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"
STATE_DIR="$XDG_STATE_HOME/quickshell"
SCRIPT_DIR="$(cd "$(/usr/bin/dirname "${BASH_SOURCE[0]}")" && pwd)"
SHELL_CONFIG_FILE="$XDG_CONFIG_HOME/catalyst/config.json"
TERMINAL_SCHEME="$SCRIPT_DIR/terminal/scheme-base.json"
# The video wallpaper is kept as data (its path in this file), not as a generated script.
# restore_video_wallpaper.sh reads it at login and whenever a video wallpaper is set.
VIDEO_WALLPAPER_FILE="$STATE_DIR/user/video_wallpaper"
RESTORE_SCRIPT="$SCRIPT_DIR/restore_video_wallpaper.sh"
THUMBNAIL_DIR="$STATE_DIR/user/mpvpaper_thumbnails"
ALLOWED_TYPES=(scheme-content scheme-expressive scheme-fidelity scheme-fruit-salad scheme-monochrome scheme-neutral scheme-rainbow scheme-tonal-spot)

# Tell the shell to save a config value
set_config() {
    printf '@set\t%s\t%s\n' "$1" "$2"
}

# Read every config value this script uses with a single jq call
read_config() {
    local values
    mapfile -t values < <(/usr/bin/jq -r '
        .background.wallpaperPath,
        .appearance.palette.type,
        .appearance.palette.accentColor,
        .appearance.wallpaperTheming.enableAppsAndShell,
        .appearance.wallpaperTheming.enableQtApps,
        .appearance.wallpaperTheming.terminalGenerationProps.forceDarkMode,
        .appearance.wallpaperTheming.terminalGenerationProps.harmony,
        .appearance.wallpaperTheming.terminalGenerationProps.harmonizeThreshold,
        .appearance.wallpaperTheming.terminalGenerationProps.termFgBoost
        | if . == null then "" else tostring end' "$SHELL_CONFIG_FILE")
    cfg_wallpaper_path="${values[0]}"
    cfg_palette_type="${values[1]}"
    cfg_accent_color="${values[2]}"
    cfg_enable_apps_shell="${values[3]}"
    cfg_enable_qt_apps="${values[4]}"
    cfg_force_dark_terminal="${values[5]}"
    cfg_harmony="${values[6]}"
    cfg_harmonize_threshold="${values[7]}"
    cfg_term_fg_boost="${values[8]}"
}

# Same list as Images.validVideoExtensions, in any letter case
is_video() {
    local ext="${1##*.}"
    case "${ext,,}" in
        mp4|webm|mkv|avi|mov) return 0 ;;
        *) return 1 ;;
    esac
}

is_allowed_type() {
    local t
    for t in "${ALLOWED_TYPES[@]}"; do
        [[ "$1" == "$t" ]] && return 0
    done
    return 1
}

warn_if_low_resolution() {
    local img="$1" max_width max_height img_width img_height
    is_video "$img" && return
    read -r max_width max_height < <(/usr/bin/hyprctl monitors -j | /usr/bin/jq -r '[([.[].width] | max), ([.[].height] | max)] | @tsv')
    read -r img_width img_height < <(/usr/bin/magick identify -format '%w %h' "$img[0]" 2>/dev/null)
    if [[ "$img_width" -lt "$max_width" || "$img_height" -lt "$max_height" ]]; then
        /usr/bin/notify-send "Low resolution wallpaper" \
            "Image resolution (${img_width}x${img_height}) is lower than screen resolution (${max_width}x${max_height})" \
            -a "Wallpaper switcher"
    fi
}

set_gtk_mode() {
    if [[ "$1" == "dark" ]]; then
        /usr/bin/gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
        /usr/bin/gsettings set org.gnome.desktop.interface gtk-theme 'adw-gtk3-dark'
    else
        /usr/bin/gsettings set org.gnome.desktop.interface color-scheme 'prefer-light'
        /usr/bin/gsettings set org.gnome.desktop.interface gtk-theme 'adw-gtk3'
    fi
}

apply_qt_colors() {
    [[ "$cfg_enable_qt_apps" == "false" ]] && return
    # kde-material-you-colors has no "auto"; the type is always resolved by now
    /usr/share/catalyst-shell/matugen/kde-material-you-colors-wrapper.sh --scheme-variant "$type_flag"
}

# Sets the wallpaper (image or video) and fills matugen_args/colorgen_args with its source
use_wallpaper() {
    local imgpath="$1"
    warn_if_low_resolution "$imgpath" &
    /usr/bin/pkill -x mpvpaper
    set_config background.wallpaperPath "$imgpath"

    if is_video "$imgpath"; then
        /usr/bin/mkdir -p "$THUMBNAIL_DIR" "$(/usr/bin/dirname "$VIDEO_WALLPAPER_FILE")"
        printf '%s\n' "$imgpath" > "$VIDEO_WALLPAPER_FILE.tmp"
        /usr/bin/mv "$VIDEO_WALLPAPER_FILE.tmp" "$VIDEO_WALLPAPER_FILE"
        "$RESTORE_SCRIPT"

        # Colors come from the first frame
        local thumbnail="$THUMBNAIL_DIR/$(/usr/bin/basename "$imgpath").jpg"
        /usr/bin/ffmpeg -y -i "$imgpath" -vframes 1 "$thumbnail" 2>/dev/null
        if [[ ! -f "$thumbnail" ]]; then
            echo "Cannot create image to colorgen"
            /usr/bin/rm -f "$VIDEO_WALLPAPER_FILE"
            exit 1
        fi
        set_config background.thumbnailPath "$thumbnail"
        matugen_args+=(image "$thumbnail")
        colorgen_args=(--path "$thumbnail")
    else
        /usr/bin/rm -f "$VIDEO_WALLPAPER_FILE"
        matugen_args+=(image "$imgpath")
        colorgen_args=(--path "$imgpath")
    fi
}

# Prefer "<name>-dark.<ext>" or "<name>-light.<ext>" next to the image when it exists
mode_variant_of() {
    local imgpath="$1" mode="$2"
    local imgdir imgbase imgname imgext stripped
    imgdir="$(/usr/bin/dirname "$imgpath")"
    imgbase="$(/usr/bin/basename "$imgpath")"
    imgname="${imgbase%.*}"
    imgext="${imgbase##*.}"
    stripped="${imgname%-dark}"
    stripped="${stripped%-light}"
    if [[ -f "$imgdir/$stripped-$mode.$imgext" ]]; then
        echo "$imgdir/$stripped-$mode.$imgext"
    elif [[ -f "$imgdir/$stripped.$imgext" ]]; then
        echo "$imgdir/$stripped.$imgext"
    else
        echo "$imgpath"
    fi
}

main() {
    local imgpath="" mode_flag="" type_flag="" noswitch=false
    local accent_set=false accent_value=""

    read_config

    while [[ $# -gt 0 ]]; do
        case "$1" in
            --mode) mode_flag="$2"; shift 2 ;;
            --type) type_flag="$2"; shift 2 ;;
            --color)
                accent_set=true
                if [[ "$2" =~ ^#?[A-Fa-f0-9]{6}$ ]]; then
                    accent_value="$2"; shift 2
                elif [[ "$2" == "clear" ]]; then
                    accent_value=""; shift 2
                else
                    accent_value="$(/usr/bin/hyprpicker --no-fancy)"; shift
                fi
                ;;
            --image) imgpath="$2"; shift 2 ;;
            --noswitch) noswitch=true; shift ;;
            *) [[ -z "$imgpath" ]] && imgpath="$1"; shift ;;
        esac
    done

    if $noswitch; then
        imgpath="$cfg_wallpaper_path"
    fi

    local accent_color="$cfg_accent_color"
    if $accent_set; then
        accent_color="$accent_value"
        set_config appearance.palette.accentColor "$accent_color"
    fi

    # With no wallpaper, accent color or --noswitch, ask for a wallpaper
    if [[ -z "$imgpath" ]] && ! $noswitch && ! [[ "$accent_color" =~ ^#?[A-Fa-f0-9]{6}$ ]]; then
        local pictures
        pictures="$(/usr/bin/xdg-user-dir PICTURES)"
        cd "$pictures/Wallpapers/showcase" 2>/dev/null || cd "$pictures/Wallpapers" 2>/dev/null || cd "$pictures" || exit 1
        imgpath="$(/usr/bin/kdialog --getopenfilename . --title 'Choose wallpaper')"
    fi

    # A new wallpaper replaces any accent color
    if [[ -n "$imgpath" ]] && ! $noswitch; then
        accent_color=""
        set_config appearance.palette.accentColor ""
    fi

    [[ -z "$type_flag" ]] && type_flag="$cfg_palette_type"
    if [[ "$type_flag" != "auto" ]] && ! is_allowed_type "$type_flag"; then
        echo "[switchwall.sh] Warning: Invalid type '$type_flag', defaulting to 'auto'" >&2
        type_flag="auto"
    fi
    if [[ "$type_flag" == "auto" ]]; then
        local detected=""
        if [[ -f "$imgpath" ]]; then
            detected="$(/usr/bin/python3 "$SCRIPT_DIR/scheme_for_image.py" "$imgpath" 2>/dev/null | /usr/bin/tr -d '\n')"
        fi
        if is_allowed_type "$detected"; then
            type_flag="$detected"
        else
            echo "[switchwall.sh] Warning: Could not auto-detect a scheme, defaulting to 'scheme-tonal-spot'" >&2
            type_flag="scheme-tonal-spot"
        fi
    fi

    if [[ "$mode_flag" == "dark" || "$mode_flag" == "light" ]] && [[ -n "$imgpath" ]]; then
        imgpath="$(mode_variant_of "$imgpath" "$mode_flag")"
    fi
    if [[ -z "$mode_flag" ]]; then
        if [[ "$(/usr/bin/gsettings get org.gnome.desktop.interface color-scheme)" == "'prefer-dark'" ]]; then
            mode_flag="dark"
        else
            mode_flag="light"
        fi
    fi

    matugen_args=(--source-color-index 0)
    colorgen_args=()
    if [[ "$accent_color" =~ ^#?[A-Fa-f0-9]{6}$ ]]; then
        matugen_args+=(color hex "$accent_color")
        colorgen_args=(--color "$accent_color")
    else
        if [[ -z "$imgpath" ]]; then
            echo 'Aborted'
            exit 0
        fi
        use_wallpaper "$imgpath"
    fi

    matugen_args+=(--mode "$mode_flag" --type "$type_flag")
    if [[ "$cfg_force_dark_terminal" == "true" ]]; then
        colorgen_args+=(--mode dark)
    else
        colorgen_args+=(--mode "$mode_flag")
    fi
    colorgen_args+=(--scheme "$type_flag" --termscheme "$TERMINAL_SCHEME" --blend_bg_fg)
    colorgen_args+=(--cache "$STATE_DIR/user/generated/color.txt")
    [[ -n "$cfg_harmony" ]] && colorgen_args+=(--harmony "$cfg_harmony")
    [[ -n "$cfg_harmonize_threshold" ]] && colorgen_args+=(--harmonize_threshold "$cfg_harmonize_threshold")
    [[ -n "$cfg_term_fg_boost" ]] && colorgen_args+=(--term_fg_boost "$cfg_term_fg_boost")

    set_gtk_mode "$mode_flag"
    /usr/bin/mkdir -p "$STATE_DIR/user/generated"

    if [[ "$cfg_enable_apps_shell" == "false" ]]; then
        echo "App and shell theming disabled, skipping matugen and color generation"
        exit 0
    fi

    /usr/bin/matugen "${matugen_args[@]}"
    /usr/bin/python3 "$SCRIPT_DIR/generate_colors_material.py" "${colorgen_args[@]}" \
        > "$STATE_DIR/user/generated/material_colors.scss"
    "$SCRIPT_DIR/applycolor.sh"

    apply_qt_colors &
    "$SCRIPT_DIR/code/material-code-set-color.sh" &
}

main "$@"
