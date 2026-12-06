#!/bin/sh
# Source-only smoke gate for the built guest. Never package this file.
set -eu
cd "$(dirname "$0")"
USER_ID=learner@example.edu CURRENT_DATE=2026-12-03 SYSTEM_PASSWORD=exercisePassword LEVEL_PASSWORD_ROOT=levelPassword \
  sh ./install.sh --non-interactive --no-login
[ "$(find /home -maxdepth 1 -type d -name 'level*' | wc -l)" -eq 10 ]
[ -d /home/scannerfeed ]
[ "$(stat -c %U /home/scannerfeed)" = scannerfeed ]
[ ! -e /usr/bin/checklevel ]
[ -f /run/polylinux-operations/ready ]
[ -f /root/.profile ]
for n in 1 2 3 4 5 6 7 8 9 10; do
  grep -q 'Exercise code:' "/home/level$n/README.txt"
  awk 'length($0)!=80 {exit 1}' "/home/level$n/README.txt"
done
before5=$(su level5 -c operations-validate)
before6=$(su level6 -c operations-validate)
before7=$(su level7 -c operations-validate)
before9=$(su level9 -c operations-validate)
if su scannerfeed -c 'cat /home/level6/work/intake/admission-list.txt' >/dev/null 2>&1; then
  echo 'scannerfeed unexpectedly read the blocked file before repair' >&2
  exit 1
fi
sh ./verify.sh > /tmp/lab12-reference-answers.txt
[ "$(wc -l < /tmp/lab12-reference-answers.txt)" -eq 10 ]
[ "$before5" != "$(su level5 -c operations-validate)" ]
[ "$before6" != "$(su level6 -c operations-validate)" ]
[ "$before7" != "$(su level7 -c operations-validate)" ]
[ "$before9" != "$(su level9 -c operations-validate)" ]
grep -q '^8 .*|200|' /tmp/lab12-reference-answers.txt
printf 'Guest smoke gate passed. Answers: /tmp/lab12-reference-answers.txt\n'
