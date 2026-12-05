#!/bin/sh
# First root login starts the exercise; later root logins leave it intact.
[ "$(id -u)" -eq 0 ] || return 0
cd /root || return 1
if [ ! -f /run/polylinux-operations/ready ]; then
    exec sh /root/install.sh
fi
printf 'Lab 12 is installed. Use su - level1, or sh /root/install.sh to reset.\n'
