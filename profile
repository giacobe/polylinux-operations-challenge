#!/bin/sh
case "$(id -un)" in level[1-9]|level10) ;; *) return 0 ;; esac
PS1='\W$ '
cd "$HOME" || exit 1
[ ! -f /etc/profile.d/polylinux-colors.sh ] || . /etc/profile.d/polylinux-colors.sh
clear
printf '%s\n' '********************************************************************************'
printf '* %-76s *\n' 'POLYLINUX: LINUX OPERATIONS CHALLENGE'
organization=$(cat /etc/polylinux-operations/organization 2>/dev/null || printf 'the service')
printf '* %-76s *\n' "You are the on-call IT operator for $organization."
printf '* %-76s *\n' 'Read README.txt; use nextlevel and prevlevel to navigate.'
printf '%s\n' '********************************************************************************'
cat README.txt
