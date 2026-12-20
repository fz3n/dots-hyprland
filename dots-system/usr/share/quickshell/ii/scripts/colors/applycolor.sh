#!/usr/bin/bash
# Fills the terminal color templates from material_colors.scss and applies them:
# escape sequences to every open terminal, and a theme file for kitty.

XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"
STATE_DIR="$XDG_STATE_HOME/quickshell"
SCRIPT_DIR="$(cd "$(/usr/bin/dirname "${BASH_SOURCE[0]}")" && pwd)"
GENERATED_DIR="$STATE_DIR/user/generated"
CONFIG_FILE="$XDG_CONFIG_HOME/illogical-impulse/config.json"

term_alpha=100 # Set this below 100 to make all terminals transparent

# The templates mark each color as "$name #"; replace that with the hex value without "#".
# Build one sed script from lines like "$primary: #aabbcc;" so each template is filled by
# a single sed run.
build_sed_script() {
  local name value
  while IFS=': ;' read -r name value _; do
    [[ "$name" == \$* && -n "$value" ]] || continue
    printf 's|\\%s #|%s|g\n' "$name" "${value#\#}"
  done < "$GENERATED_DIR/material_colors.scss"
}

apply_kitty() {
  /usr/bin/sed -f "$sed_script" "$SCRIPT_DIR/terminal/kitty-theme.conf" \
    > "$GENERATED_DIR/terminal/kitty-theme.conf"
  # Reload running kitty instances (no-op when none are running)
  /usr/bin/pkill -USR1 -x kitty
}

apply_anyterm() {
  /usr/bin/sed -f "$sed_script" -e "s/\$alpha/$term_alpha/g" "$SCRIPT_DIR/terminal/sequences.txt" \
    > "$GENERATED_DIR/terminal/sequences.txt"
  local file
  for file in /dev/pts/[0-9]*; do
    [[ -c "$file" ]] || continue
    # In the background, so a terminal that isn't reading can't hold this script up
    /usr/bin/cat "$GENERATED_DIR/terminal/sequences.txt" > "$file" &
  done
}

if [[ "$(/usr/bin/jq -r '.appearance.wallpaperTheming.enableTerminal' "$CONFIG_FILE")" != "true" ]]; then
  exit 0
fi

/usr/bin/mkdir -p "$GENERATED_DIR/terminal"
sed_script=$(/usr/bin/mktemp)
trap '/usr/bin/rm -f "$sed_script"' EXIT
build_sed_script > "$sed_script"

apply_anyterm
apply_kitty
exit 0
