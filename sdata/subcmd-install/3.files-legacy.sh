# This script is meant to be sourced.
# It's not for directly running.

# shellcheck shell=bash

#####################################################################################
# MISC (For dots/.config/* but not Hyprland, not fontconfig)
case "${SKIP_MISCCONF}" in
  true) true;;
  *)
    for i in $(find dots/.config/ -mindepth 1 -maxdepth 1 ! -name 'hypr' ! -name 'fontconfig' -exec basename {} \;); do
#      i="dots/.config/$i"
      echo "[$0]: Found target: dots/.config/$i"
      if [ -d "dots/.config/$i" ];then install_dir__sync "dots/.config/$i" "$XDG_CONFIG_HOME/$i"
      elif [ -f "dots/.config/$i" ];then install_file "dots/.config/$i" "$XDG_CONFIG_HOME/$i"
      fi
    done
    install_dir "dots/.local/share/konsole" "${XDG_DATA_HOME}"/konsole
    ;;
esac

# Quickshell is installed under /usr/share by install_shell_package in 3.files.sh

case "${SKIP_FONTCONFIG}" in
  true) true;;
  *)
    case "$FONTSET_DIR_NAME" in
      "") install_dir__sync dots/.config/fontconfig "$XDG_CONFIG_HOME"/fontconfig ;;
      *) install_dir__sync dots-extra/fontsets/$FONTSET_DIR_NAME "$XDG_CONFIG_HOME"/fontconfig ;;
    esac;;
esac

# For Hyprland
case "${SKIP_HYPRLAND}" in
  true) true;;
  *)
    # The default Lua config is installed root-owned in /usr/share/illogical-impulse/hypr/hyprland
    # by install_shell_package. Older installs copied it to ~/.config/hypr/hyprland: keep the
    # generated files from there, then move that folder aside.
    old_hypr_defaults="${XDG_CONFIG_HOME}/hypr/hyprland"
    if [ -d "$old_hypr_defaults" ]; then
      if [ -f "$old_hypr_defaults/shellOverrides/main.lua" ] && [ ! -f "${XDG_CONFIG_HOME}/hypr/shellOverrides/main.lua" ]; then
        x mkdir -p "${XDG_CONFIG_HOME}/hypr/shellOverrides"
        x cp "$old_hypr_defaults/shellOverrides/main.lua" "${XDG_CONFIG_HOME}/hypr/shellOverrides/main.lua"
      fi
      if [ -f "$old_hypr_defaults/colors.lua" ] && [ ! -f "${XDG_CONFIG_HOME}/hypr/colors.lua" ]; then
        x cp "$old_hypr_defaults/colors.lua" "${XDG_CONFIG_HOME}/hypr/colors.lua"
      fi
      x mv "$old_hypr_defaults" "${old_hypr_defaults}.old-$(date +%Y%m%d%H%M%S)"
    fi
    # Generated files: the shell writes shellOverrides/main.lua and matugen writes colors.lua
    install_dir__ignore_existing "dots/.config/hypr/shellOverrides" "${XDG_CONFIG_HOME}/hypr/shellOverrides"
    if [ ! -f "${XDG_CONFIG_HOME}/hypr/colors.lua" ]; then
      install_file "dots/.config/hypr/colors.lua" "${XDG_CONFIG_HOME}/hypr/colors.lua"
    fi
    if [ -f "${XDG_CONFIG_HOME}/hypr/hyprland.conf" ]; then
      mv "${XDG_CONFIG_HOME}/hypr/hyprland.conf" "${XDG_CONFIG_HOME}/hypr/hyprland.conf.old" # disable old config
      echo 'hyprland.conf has been renamed to hyprland.conf.old. This is to allow the new lua config to load.'
    fi
    install_file__auto_backup "dots/.config/hypr/hyprlock.conf" "${XDG_CONFIG_HOME}/hypr/hyprlock.conf"
    if [[ "${SKIP_HYPRLAND_ENTRY}" != true ]]; then
      install_file "dots/.config/hypr/hyprland.lua" "${XDG_CONFIG_HOME}/hypr/hyprland.lua"
    fi
    install_file__auto_backup "dots/.config/hypr/hypridle.conf" "${XDG_CONFIG_HOME}/hypr/hypridle.conf"

    install_dir__ignore_existing "dots/.config/hypr/custom" "${XDG_CONFIG_HOME}/hypr/custom"
    ;;
esac

install_file "dots/.local/share/icons/illogical-impulse.svg" "${XDG_DATA_HOME}"/icons/illogical-impulse.svg
