#!/usr/bin/bash
# Create freedesktop thumbnails (~/.cache/thumbnails/<size>) for the images and videos in a
# folder, with ImageMagick. A video's thumbnail is its first frame, decoded by ffmpeg.
# https://specifications.freedesktop.org/thumbnail-spec/latest/
#
# Usage: thumbgen.sh --size normal|large|x-large|xx-large --dir <folder>
#
# Prints one line per image, which the shell reads for its progress bar:
#     PROGRESS <done>/<total> FILE <path>
set -u
# The spec asks for private thumbnails: folders 700, files 600
umask 077

size_name=normal
dir=""
while [[ $# -gt 0 ]]; do
    case "$1" in
        -s|--size) size_name="$2"; shift 2 ;;
        -d|--dir) dir="$2"; shift 2 ;;
        *) echo "thumbgen: unknown argument: $1" >&2; exit 2 ;;
    esac
done

case "$size_name" in
    normal) px=128 ;;
    large) px=256 ;;
    x-large) px=512 ;;
    xx-large) px=1024 ;;
    *) echo "thumbgen: unknown size: $size_name" >&2; exit 2 ;;
esac
if [[ ! -d "$dir" ]]; then
    echo "thumbgen: not a folder: $dir" >&2
    exit 2
fi

cache_dir="${XDG_CACHE_HOME:-$HOME/.cache}/thumbnails/$size_name"
/usr/bin/mkdir -p "$cache_dir"

# file:// URI with each byte outside A-Z a-z 0-9 - _ . ! ~ * ' ( ) / percent-encoded,
# the same encoding ThumbnailImage.qml uses (encodeURIComponent per path segment)
# to find the thumbnail by the MD5 of this URI
file_uri() {
    local LC_ALL=C path="$1" out="" ch i
    for ((i = 0; i < ${#path}; i++)); do
        ch="${path:i:1}"
        case "$ch" in
            [A-Za-z0-9/_.!~*\'\(\)-]) out+="$ch" ;;
            *) printf -v ch '%%%02X' "'$ch"; out+="$ch" ;;
        esac
    done
    printf 'file://%s' "$out"
}

# The types the wallpaper selector shows as thumbnails (Images.qml), in any letter case
is_video() {
    case "${1,,}" in
        *.mp4|*.webm|*.mkv|*.avi|*.mov) return 0 ;;
        *) return 1 ;;
    esac
}
files=()
for f in "${dir%/}"/*; do
    [[ -f "$f" ]] || continue
    case "${f,,}" in
        *.jpg|*.jpeg|*.png|*.webp|*.avif|*.bmp|*.tif|*.tiff|*.svg) files+=("$f") ;;
        *) is_video "$f" && files+=("$f") ;;
    esac
done

# Writes the first frame of a video (or of an image ImageMagick can't read, like AVIF
# without libheif) to stdout as PNG
first_frame_png() {
    /usr/bin/ffmpeg -nostdin -v error -i "$1" -frames:v 1 -an -sn -f image2pipe -c:v png -
}

# Writes the thumbnail of $1 to $2. [0]: first frame or page only. ">": shrink large
# images, never enlarge small ones. -set expands % escapes, so the URI's % signs are doubled.
make_thumbnail() {
    local src="$1" out="$2"
    local opts=(-auto-orient -thumbnail "${px}x${px}>" -set Thumb::URI "${uri//%/%%}" -set Thumb::MTime "$mtime")
    if ! is_video "$src" && /usr/bin/magick "${src}[0]" "${opts[@]}" "png:$out" 2>/dev/null; then
        return 0
    fi
    first_frame_png "$src" | /usr/bin/magick png:- "${opts[@]}" "png:$out"
}

done_count=0
for f in "${files[@]}"; do
    uri="$(file_uri "$f")"
    hash="$(printf '%s' "$uri" | /usr/bin/md5sum)"
    thumb="$cache_dir/${hash%% *}.png"
    mtime="$(/usr/bin/stat -c %Y -- "$f")"
    # Skip when a thumbnail for this version of the file exists
    if [[ ! -f "$thumb" ]] || [[ "$(/usr/bin/magick identify -format '%[Thumb::MTime]' "$thumb" 2>/dev/null)" != "$mtime" ]]; then
        tmp="$cache_dir/.${hash%% *}.$$.png"
        if make_thumbnail "$f" "$tmp"; then
            /usr/bin/mv -f -- "$tmp" "$thumb"
        else
            /usr/bin/rm -f -- "$tmp"
            echo "thumbgen: could not thumbnail $f" >&2
        fi
    fi
    done_count=$((done_count + 1))
    echo "PROGRESS $done_count/${#files[@]} FILE $f"
done
