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
    printf 'Record type: ticket-list delivery receipt\n'
    printf 'Venue: Harbor Hall\n'
    printf 'Performing act: %s\n' "$3"
    printf 'Event date: %s\nDoors open: %s\n' "$8" "$9"
    printf 'Event ID: %s\nExport ID: %s\n' "$4" "$5"
    printf 'Scanner channel: %s\nDelivery status: %s\n' "$6" "$7"
    printf 'Issued by: ticketing export service\n'
    printf 'Note: delivery to this server does not prove scanner publication.\n'
  } > "$1/$2"
}
write_receipt "$LEVEL_HOME/data/exports/$branch" "$SHOW.receipt" "$ACT" "$EVENT" "$SHOW" production received "$currentDate" "$DOORS"
write_receipt "$LEVEL_HOME/data/exports/$branch" "$draft_export.receipt" "$ACT" "$EVENT" "$draft_export" production superseded "$currentDate" "$DOORS"
write_receipt "$LEVEL_HOME/data/exports/incoming" "$SHOW.receipt" "$ACT" "$EVENT" "$SHOW" production held "$currentDate" "$DOORS"
write_receipt "$LEVEL_HOME/data/exports/incoming" "$draft_export.receipt" "$ACT" "$EVENT" "$draft_export" production incomplete "$currentDate" "$DOORS"
write_receipt "$LEVEL_HOME/data/exports/preview" "$preview_export.receipt" "$ACT" "$EVENT" "$preview_export" preview received "$currentDate" "$DOORS"
write_receipt "$LEVEL_HOME/data/exports/preview" "$SHOW.receipt" "$ACT" "$EVENT" "$SHOW" preview received "$currentDate" "$DOORS"
write_receipt "$LEVEL_HOME/data/exports/archive" "$old_export.receipt" 'Copper Avenue' "$old_event" "$old_export" production received "$old_date" '19:00'
write_receipt "$LEVEL_HOME/data/exports/archive" "$SHOW.receipt" 'Copper Avenue' "$old_event" "$SHOW" production received "$old_date" '19:00'
readme "Ticketing sends each show's ticket list and cancellation updates together as an export. A delivery receipt records whether that export reached this server; it does not prove the scanners loaded it. Search data/exports for the receipt matching event $EVENT, export $SHOW, production scanner channel, and received delivery status. Submit its path relative to data/exports, including the .receipt filename."
finish_level
