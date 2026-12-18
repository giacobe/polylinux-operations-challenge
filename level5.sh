#!/bin/sh
set -eu
. "$INSTALL_ROOT/resources.sh"; init_level
mkdir -p "$LEVEL_HOME/work/staging" "$LEVEL_HOME/work/quarantine" "$LEVEL_HOME/work/intake"
a="batch-a-$(case_value batch-a 4).csv"; b="batch-b-$(case_value batch-b 4).csv"; c="cancel-$(case_value cancel 4).csv"
printf '%s_id,status,event\nA01,valid,%s\n' "$RECORD_LABEL" "$EVENT" > "$LEVEL_HOME/work/staging/$a"
printf '%s_id,status,event\nB02,valid,%s\n' "$RECORD_LABEL" "$EVENT" > "$LEVEL_HOME/work/quarantine/$b"
printf '%s_id,status,event\nC03,canceled,%s\n' "$RECORD_LABEL" "$EVENT" > "$LEVEL_HOME/work/staging/$c"
printf '%s_id,status,event\nOLD,expired,EV-OLD\n' "$RECORD_LABEL" > "$LEVEL_HOME/work/quarantine/old-event.csv"
printf '%s_id,status,event\nP01,test,%s\n' "$RECORD_LABEL" "$EVENT" > "$LEVEL_HOME/work/staging/preview-only.csv"
printf '%s_id,status,event\nD01,held,%s\n' "$RECORD_LABEL" "$EVENT" > "$LEVEL_HOME/work/quarantine/incomplete-export.csv"
{
  printf '%s approved %s file list\n' "$ORG" "$LIST_LABEL"
  printf 'Event: %s\nExport: %s\nActivity: %s\n' "$EVENT" "$SHOW" "$ACT"
  printf 'Move to intake: %s\nMove to intake: %s\nMove to intake: %s\n' "$a" "$b" "$c"
  printf 'Other files in staging and quarantine are outside this export.\n'
} > "$LEVEL_HOME/data/approved-file-list.txt"
readme "The approved file list in data/approved-file-list.txt names the $RECORD_LABEL records and cancellation updates for event $EVENT and export $SHOW. Find those files under work/staging and work/quarantine, then move exactly those files into work/intake. Leave all other files and directories untouched. Run operations-validate and submit its 16-character lowercase hexadecimal code; it captures state without judging it."
finish_level
