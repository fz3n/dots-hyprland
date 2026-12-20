#!/usr/bin/bash
# Based on https://unix.stackexchange.com/a/602935

SCRIPT_DIR="$(cd "$(/usr/bin/dirname "${BASH_SOURCE[0]}")" && pwd)"

# Skip if already unlocked
if "${SCRIPT_DIR}/is_unlocked.sh"; then
    exit 1
fi

# Prompt for password if not provided
if [[ -z "${UNLOCK_PASSWORD}" ]]; then
    echo -n 'Login password: ' >&2
    read -s UNLOCK_PASSWORD || return
fi

# Unlock
/usr/bin/killall -q -u "$(/usr/bin/whoami)" gnome-keyring-daemon
eval $(echo -n "${UNLOCK_PASSWORD}" \
           | /usr/bin/gnome-keyring-daemon --daemonize --login \
           | /usr/bin/sed -e 's/^/export /')
unset UNLOCK_PASSWORD
echo '' >&2
