#!/bin/sh
set -eu
. "$INSTALL_ROOT/resources.sh"; init_level
branch="staging-$(short branch 4)"
old_event="EV-$(short old-event 6)"
[ "$old_event" != "$EVENT" ] || old_event='EV-previous'
old_date=$(date -u -d "$currentDate - 1 day" +%F)
old_export="old-$(short old-export 8)"
preview_export="preview-$(short preview-export 8)"
draft_export="draft-$(short draft-export 8)"
mkdir -p "$LEVEL_HOME/data/exports/$branch" "$LEVEL_HOME/data/exports/archive" "$LEVEL_HOME/data/exports/incoming" "$LEVEL_HOME/data/exports/preview"
write_receipt() {
  {
    printf 'Record type: %s delivery receipt\n' "$LIST_LABEL"
    printf 'Organization: %s\n' "$ORG"
    printf 'Activity: %s\n' "$3"
    printf 'Service date: %s\n%s: %s\n' "$8" "$SCHEDULE_LABEL" "$9"
    printf 'Event ID: %s\nExport ID: %s\n' "$4" "$5"
    printf 'Station channel: %s\nDelivery status: %s\n' "$6" "$7"
    printf 'Issued by: %s export service\n' "$SOURCE_TEAM"
    printf 'Note: delivery to this server does not prove station publication.\n'
  } > "$1/$2"
}
write_receipt "$LEVEL_HOME/data/exports/$branch" "$SHOW.receipt" "$ACT" "$EVENT" "$SHOW" production received "$currentDate" "$DOORS"
write_receipt "$LEVEL_HOME/data/exports/$branch" "$draft_export.receipt" "$ACT" "$EVENT" "$draft_export" production superseded "$currentDate" "$DOORS"
write_receipt "$LEVEL_HOME/data/exports/incoming" "$SHOW.receipt" "$ACT" "$EVENT" "$SHOW" production held "$currentDate" "$DOORS"
write_receipt "$LEVEL_HOME/data/exports/incoming" "$draft_export.receipt" "$ACT" "$EVENT" "$draft_export" production incomplete "$currentDate" "$DOORS"
write_receipt "$LEVEL_HOME/data/exports/preview" "$preview_export.receipt" "$ACT" "$EVENT" "$preview_export" preview received "$currentDate" "$DOORS"
write_receipt "$LEVEL_HOME/data/exports/preview" "$SHOW.receipt" "$ACT" "$EVENT" "$SHOW" preview received "$currentDate" "$DOORS"
write_receipt "$LEVEL_HOME/data/exports/archive" "$old_export.receipt" 'Previous activity' "$old_event" "$old_export" production received "$old_date" "$DOORS"
write_receipt "$LEVEL_HOME/data/exports/archive" "$SHOW.receipt" 'Previous activity' "$old_event" "$SHOW" production received "$old_date" "$DOORS"
readme "$SOURCE_TEAM sends each activity's $LIST_LABEL and cancellation updates together as an export. A delivery receipt records whether that export reached this server; it does not prove the stations loaded it. Search data/exports for the receipt matching event $EVENT, export $SHOW, production station channel, and received delivery status. Submit its path relative to data/exports, including the .receipt filename."
finish_level
