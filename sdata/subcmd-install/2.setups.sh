# This script is meant to be sourced.
# It's not for directly running.

function setup_user_group(){
  if [[ -z $(getent group i2c) ]]; then
    x sudo groupadd i2c
  fi
  x sudo usermod -aG video,i2c,input "$(whoami)"
}
#####################################################################################
# Python packages come from pacman (illogical-impulse-python); there is no venv anymore.
# Move aside the venv that older installs created, so nothing uses it by mistake.
if [[ -d "$XDG_STATE_HOME/quickshell/.venv" ]]; then
  v mv "$XDG_STATE_HOME/quickshell/.venv" "$XDG_STATE_HOME/quickshell/.venv.old-$(date +%Y%m%d%H%M%S)"
fi

showfun setup_user_group
v setup_user_group

if [[ -d /run/systemd/system ]]; then
  if systemctl --version >/dev/null 2>&1; then
    v bash -c "echo i2c-dev | sudo tee /etc/modules-load.d/i2c-dev.conf"
    # When $DBUS_SESSION_BUS_ADDRESS and $XDG_RUNTIME_DIR are empty, it commonly means that the current user has been logged in with `su - user` or `ssh user@hostname`. In such case `systemctl --user enable <service>` is not usable. It should be `sudo systemctl --machine=$(whoami)@.host --user enable <service>` instead.
    if [[ ! -z "${DBUS_SESSION_BUS_ADDRESS}" ]]; then
      v systemctl --user enable ydotool --now
    else
      v sudo systemctl --machine=$(whoami)@.host --user enable ydotool --now
    fi
    v sudo systemctl enable bluetooth --now
  else
    echo -e "${STY_RED}Systemd detected, but the systemctl command is unavailable.${STY_RST}"
    pause
  fi
else
  printf "${STY_RED}"
  printf "====================INIT SYSTEM NOT FOUND====================\n"
  printf "${STY_RST}"
  pause
fi

v gsettings set org.gnome.desktop.interface font-name 'Google Sans Flex Medium 11 @opsz=11,wght=500'
v gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
v kwriteconfig6 --file kdeglobals --group KDE --key widgetStyle Darkly
