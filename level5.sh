#!/bin/sh
set -eu
. "$INSTALL_ROOT/resources.sh"; init_level
mkdir -p "$LEVEL_HOME/work/staging" "$LEVEL_HOME/work/quarantine" "$LEVEL_HOME/work/intake"
a="batch-a-$(case_value batch-a 4).csv"; b="batch-b-$(case_value batch-b 4).csv"; c="cancel-$(case_value cancel 4).csv"
printf 'ticket_id,status,event\nA01,valid,%s\n' "$EVENT" > "$LEVEL_HOME/work/staging/$a"
printf 'ticket_id,status,event\nB02,valid,%s\n' "$EVENT" > "$LEVEL_HOME/work/quarantine/$b"
printf 'ticket_id,status,event\nC03,canceled,%s\n' "$EVENT" > "$LEVEL_HOME/work/staging/$c"
printf 'ticket_id,status,event\nOLD,expired,EV-OLD\n' > "$LEVEL_HOME/work/quarantine/old-event.csv"
printf 'ticket_id,status,event\nP01,test,%s\n' "$EVENT" > "$LEVEL_HOME/work/staging/preview-only.csv"
printf 'ticket_id,status,event\nD01,held,%s\n' "$EVENT" > "$LEVEL_HOME/work/quarantine/incomplete-export.csv"
{
  printf 'Harbor Hall approved admission file list\n'
  printf 'Event: %s\nTicket-list export: %s\nAct: %s\n' "$EVENT" "$SHOW" "$ACT"
  printf 'Move to intake: %s\nMove to intake: %s\nMove to intake: %s\n' "$a" "$b" "$c"
  printf 'Other files in staging and quarantine are outside this export.\n'
} > "$LEVEL_HOME/data/approved-file-list.txt"
readme "The approved file list in data/approved-file-list.txt names the ticket and cancellation files for event $EVENT and export $SHOW. Find those files under work/staging and work/quarantine, then move exactly those files into work/intake. Leave all other files and directories untouched. Run operations-validate and submit its 16-character lowercase hexadecimal code; it captures state without judging it."
finish_level
