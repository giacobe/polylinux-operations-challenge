#!/bin/sh
set -eu
. "$INSTALL_ROOT/resources.sh"; init_level
revision="REV-$(short revision 6)"
mkdir -p "$LEVEL_HOME/work/reviews"
write_list() {
  {
    printf '%s %s file list\n' "$ORG" "$LIST_LABEL"
    printf 'Event: %s\n%s export: %s\n' "$2" "$LIST_LABEL" "$3"
    printf 'Review: %s\nStation channel: %s\nRevision: %s\n' "$4" "$5" "$6"
    printf 'Activity: %s\n%s: %s\n' "$ACT" "$SCHEDULE_LABEL" "$DOORS"
    printf 'Files: batch-a-%s.csv, batch-b-%s.csv, cancel-%s.csv\n' "$(case_value batch-a 4)" "$(case_value batch-b 4)" "$(case_value cancel 4)"
  } > "$LEVEL_HOME/work/reviews/$1"
}
write_list "01-$(short archive-a 5).txt" "$EVENT" "$SHOW" draft production 'REV-DRAFT'
write_list "02-$(short archive-b 5).txt" "$EVENT" "$SHOW" approved production "$revision"
write_list "03-$(short archive-c 5).txt" "$EVENT" preview-list approved preview 'REV-PREVIEW'
write_list "04-$(short archive-d 5).txt" EV-OLD old-list approved production 'REV-OLD'
find "$LEVEL_HOME/work/reviews" -exec touch -t 202001010000 {} \;
( cd "$LEVEL_HOME/work" && tar -cf - reviews | gzip -n > "$LEVEL_HOME/data/list-history.tar.gz" )
rm -rf "$LEVEL_HOME/work/reviews"
readme "The import retained an archive of reviewed file lists. Each list names the $RECORD_LABEL records and cancellation updates expected in an export. Inspect data/list-history.tar.gz and identify the revision approved for event $EVENT, export $SHOW, and production stations. Submit its exact REV- identifier."
finish_level
