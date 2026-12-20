# This script is meant to be sourced.
# It's not for directly running.

# shellcheck shell=bash

function setup_user_group(){
  if ! getent group i2c >/dev/null; then
    x sudo groupadd i2c
  fi
  x sudo usermod -aG video,i2c,input "$(whoami)"
}
function load_i2c_dev_at_boot(){
  echo i2c-dev | sudo tee /etc/modules-load.d/i2c-dev.conf >/dev/null
}
#####################################################################################
# Python packages come from pacman (illogical-impulse-python); there is no venv anymore.
# Move aside the venv that older installs created, so nothing uses it by mistake.
if [[ -d "$XDG_STATE_HOME/quickshell/.venv" ]]; then
  v mv "$XDG_STATE_HOME/quickshell/.venv" "$XDG_STATE_HOME/quickshell/.venv.old-$(date +%Y%m%d%H%M%S)"
fi

showfun setup_user_group
v setup_user_group

showfun load_i2c_dev_at_boot
v load_i2c_dev_at_boot

# An empty $DBUS_SESSION_BUS_ADDRESS usually means a login through `su - user` or ssh,
# where `systemctl --user` cannot reach the user manager, so go through the system manager.
if [[ -n "${DBUS_SESSION_BUS_ADDRESS}" ]]; then
  v systemctl --user enable ydotool --now
else
  v sudo systemctl --machine="$(whoami)@.host" --user enable ydotool --now
fi
v sudo systemctl enable bluetooth --now

v gsettings set org.gnome.desktop.interface font-name 'Google Sans Flex Medium 11 @opsz=11,wght=500'
v gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
v kwriteconfig6 --file kdeglobals --group KDE --key widgetStyle Darkly
