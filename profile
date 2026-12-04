#!/bin/sh
PS1='\W$ '
cd "$HOME" || exit 1
[ ! -f /etc/profile.d/polylinux-colors.sh ] || . /etc/profile.d/polylinux-colors.sh
clear
printf '%s\n' '****************************************'
printf '%s\n' '* POLYLINUX: LINUX OPERATIONS         *'
printf '%s\n' '* Read README.txt for this stage.      *'
printf '%s\n' '* nextlevel / prevlevel to navigate.   *'
printf '%s\n' '****************************************'
cat README.txt
