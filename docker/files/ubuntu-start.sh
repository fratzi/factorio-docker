#!/bin/bash
# Called only by the regular image. No user-supplied program runs as root.
set -euo pipefail

if [[ ! $PUID =~ ^[1-9][0-9]*$ || ! $PGID =~ ^[1-9][0-9]*$ ]]; then
    echo "PUID and PGID must be non-zero numeric IDs." >&2
    exit 1
fi

if [[ ! -x /opt/factorio/bin/x64/factorio || ! -f /opt/factorio/data/base/info.json ]]; then
    echo "Install the native Factorio server under /factorio/headless (bin/ and data/)." >&2
    exit 1
fi

if [[ $UPDATE_OS_ON_START == true ]]; then
    export DEBIAN_FRONTEND=noninteractive
    apt_options=(
        -o Dir::Etc::sourcelist=/etc/apt/factorio-security.list
        -o Dir::Etc::sourceparts=-
        -o Acquire::Retries=1
        -o Acquire::https::Timeout=15
    )
    if apt-get "${apt_options[@]}" update --error-on=any; then
        apt-get "${apt_options[@]}" -y --with-new-pkgs upgrade
        rm -rf /var/lib/apt/lists/*
    else
        echo "WARNING: Security index unavailable. Starting with existing packages." >&2
    fi
fi

# Retain the upstream volume ownership behavior, except for the host's game files.
usermod -o -u "$PUID" factorio
groupmod -o -g "$PGID" factorio
find /factorio -path /factorio/headless -prune -o \
    \( ! -uid "$PUID" -o ! -gid "$PGID" \) -exec chown -h "$PUID:$PGID" {} +
exec setpriv --reuid="$PUID" --regid="$PGID" --clear-groups --no-new-privs -- "$@"
