#!/bin/sh
set -eu
. "$INSTALL_ROOT/resources.sh"; init_level
revision="REV-$(short revision 6)"
mkdir -p "$LEVEL_HOME/work/manifests"
printf 'event=%s\nrevision=REV-DRAFT\nstatus=draft\n' "$EVENT" > "$LEVEL_HOME/work/manifests/draft.txt"
printf 'event=%s\nrevision=%s\nstatus=approved\n' "$EVENT" "$revision" > "$LEVEL_HOME/work/manifests/approved.txt"
printf 'event=EV-OLD\nrevision=REV-OLD\nstatus=approved\n' > "$LEVEL_HOME/work/manifests/old.txt"
find "$LEVEL_HOME/work/manifests" -exec touch -t 202001010000 {} \;
( cd "$LEVEL_HOME/work" && tar -cf - manifests | gzip -n > "$LEVEL_HOME/data/manifests.tar.gz" )
rm -rf "$LEVEL_HOME/work/manifests"
readme "Inspect data/manifests.tar.gz. Find the approved manifest for $EVENT and submit its exact REV- identifier. Do not use the draft or old event."
finish_level
