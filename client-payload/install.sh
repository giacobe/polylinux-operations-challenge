#!/bin/sh
set -eu
umask 022
cd "$(dirname "$0")"
INSTALL_ROOT=$(pwd); export INSTALL_ROOT
. "$INSTALL_ROOT/resources.sh"
SYSTEM_PASSWORD=${SYSTEM_PASSWORD:-systemPassword}
LEVEL_PASSWORD_ROOT=${LEVEL_PASSWORD_ROOT:-levelPassword}
currentDate=${CURRENT_DATE:-$(date +%Y-%m-%d)}
export SYSTEM_PASSWORD LEVEL_PASSWORD_ROOT currentDate
case "$currentDate" in ????-??-??) ;; *) die 'CURRENT_DATE must be YYYY-MM-DD' ;; esac
NON_INTERACTIVE=0; NO_LOGIN=0
for arg in "$@"; do
    case "$arg" in --non-interactive) NON_INTERACTIVE=1 ;; --no-login) NO_LOGIN=1 ;; *) die "unknown option: $arg" ;; esac
done
if [ "$NON_INTERACTIVE" -eq 1 ]; then USER_ID=${USER_ID:-student@example.edu}; else
    while :; do
      printf 'Email address: '; IFS= read -r USER_ID
      printf 'Use %s? (y/n) ' "$USER_ID"; IFS= read -r confirmation
      [ "$confirmation" = y ] && break
    done
fi
USER_ID=$(printf '%s' "$USER_ID" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//' | tr '[:upper:]' '[:lower:]')
[ -n "$USER_ID" ] || die 'email address cannot be empty'
export USER_ID
for cmd in adduser awk cat chgrp chmod chown cp curl cut date find grep gzip httpd id kill ln mkdir mv passwd ps readlink sed sha256sum sleep sort ss stat su tar touch tr; do required "$cmd"; done
CASE_HASH=$(case_hash); export CASE_HASH
mkdir -p /home /etc/profile.d /run/polylinux-operations
mkdir -p /etc/polylinux-operations/stages
load_theme
printf '%s\n' "$ORG" > /etc/polylinux-operations/organization
chmod 644 /etc/polylinux-operations/organization
rm -f /run/polylinux-operations/ready
for slot in 1 2 3 4 5 6 7 8 9 10; do
    for role in preview station-a station-b scanner-a scanner-b; do
        pidfile="/home/level$slot/data/$role.pid"
        [ -r "$pidfile" ] || continue
        pid=$(cat "$pidfile")
        case "$pid" in ''|*[!0-9]*) continue ;; esac
        if [ -r "/proc/$pid/cmdline" ] &&
           tr '\000' ' ' < "/proc/$pid/cmdline" | grep -Fq "lab12-$role 36000"; then
            kill "$pid" || true
        fi
    done
done
for role in production preview; do
    pidfile="/run/polylinux-operations/httpd-$role.pid"
    [ -r "$pidfile" ] || continue
    pid=$(cat "$pidfile")
    case "$pid" in ''|*[!0-9]*) continue ;; esac
    if [ -r "/proc/$pid/cmdline" ] &&
       tr '\000' ' ' < "/proc/$pid/cmdline" | grep -Fq 'httpd -f -p 127.0.0.1:'; then
        kill "$pid" || true
    fi
    rm -f "$pidfile"
done
sleep 1
cp "$INSTALL_ROOT/profile" /etc/profile
cp "$INSTALL_ROOT/polylinux-colors.sh" /etc/profile.d/polylinux-colors.sh
for helper in nextlevel prevlevel operations-validate; do cp "$INSTALL_ROOT/$helper" "/usr/bin/$helper"; chmod 755 "/usr/bin/$helper"; done
if ! id feedagent >/dev/null 2>&1; then
    adduser -D -g 'Operations feed service' feedagent
fi
mkdir -p /home/feedagent
chown feedagent:feedagent /home/feedagent
chmod 700 /home/feedagent
levelnumber=1
while [ "$levelnumber" -le 10 ]; do
    levelToBuild="level$levelnumber"; LEVEL_HOME="/home/$levelToBuild"
    stage=$(stage_for_slot "$levelnumber")
    levelPassword="${LEVEL_PASSWORD_ROOT}${stage}"
    level_HASH=$(printf '%s%s%s%s' "$USER_ID" "$currentDate" "$SYSTEM_PASSWORD" "$levelPassword" | sha256sum | cut -c 1-64)
    export levelnumber levelToBuild LEVEL_HOME levelPassword level_HASH
    if ! id "$levelToBuild" >/dev/null 2>&1; then adduser -D -g 'Operations learner' "$levelToBuild"; fi
    passwd -d "$levelToBuild" >/dev/null 2>&1 || true
    case "$LEVEL_HOME" in /home/level[1-9]|/home/level10) rm -rf "$LEVEL_HOME" ;; *) die "unsafe home: $LEVEL_HOME" ;; esac
    mkdir -p "$LEVEL_HOME"
    printf '%s\n' "$stage" > "/etc/polylinux-operations/stages/$levelToBuild"
    chmod 644 "/etc/polylinux-operations/stages/$levelToBuild"
    sh "$INSTALL_ROOT/level$stage.sh"
    levelnumber=$((levelnumber + 1))
done
touch /run/polylinux-operations/ready
if [ "$NO_LOGIN" -eq 0 ]; then exec su -l level1; fi
