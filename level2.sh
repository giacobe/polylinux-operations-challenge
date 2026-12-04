#!/bin/sh
set -eu
. "$INSTALL_ROOT/resources.sh"; init_level
branch="staging-$(short branch 4)"; target="$branch/$SHOW.bundle"
mkdir -p "$LEVEL_HOME/data/bundles/$branch" "$LEVEL_HOME/data/bundles/archive" "$LEVEL_HOME/data/bundles/incoming"
printf 'event=%s\nbundle=%s\nstatus=received\n' "$EVENT" "$SHOW" > "$LEVEL_HOME/data/bundles/$target"
printf 'event=EV-OLD\nbundle=%s\nstatus=received\n' "$SHOW" > "$LEVEL_HOME/data/bundles/archive/$SHOW.bundle"
printf 'event=%s\nbundle=show-draft\nstatus=held\n' "$EVENT" > "$LEVEL_HOME/data/bundles/incoming/draft.bundle"
readme "Find the received bundle for event $EVENT under data/bundles. Submit its path relative to data/bundles, including the filename."
finish_level
