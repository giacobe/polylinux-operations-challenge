#!/bin/sh
set -eu
. "$INSTALL_ROOT/resources.sh"; init_level
mkdir -p "$LEVEL_HOME/work/staging" "$LEVEL_HOME/work/quarantine" "$LEVEL_HOME/work/intake"
a="batch-$(short batch-a 4).csv"; b="batch-$(short batch-b 4).csv"; c="cancel-$(short cancel 4).csv"
printf 'ticket,status\nA01,valid\n' > "$LEVEL_HOME/work/staging/$a"
printf 'ticket,status\nB02,valid\n' > "$LEVEL_HOME/work/quarantine/$b"
printf 'ticket,status\nC03,canceled\n' > "$LEVEL_HOME/work/staging/$c"
printf 'ticket,status\nOLD,expired\n' > "$LEVEL_HOME/work/quarantine/old-event.csv"
printf 'event=%s\nmove=%s\nmove=%s\nmove=%s\n' "$EVENT" "$a" "$b" "$c" > "$LEVEL_HOME/data/approved-manifest.txt"
readme 'Move exactly the three files listed in data/approved-manifest.txt from work/staging or work/quarantine to work/intake. Preserve unrelated files. Run operations-validate and submit its 16-character lowercase hexadecimal code. It captures the current work tree without checking it.'
finish_level
