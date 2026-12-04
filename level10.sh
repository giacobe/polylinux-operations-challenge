#!/bin/sh
set -eu
. "$INSTALL_ROOT/resources.sh"; init_level
cause="CAUSE-$(short cause 5)"; marker="REST-$(short restored 6)"
count=$((3 + 0x$(short count 1) % 5))
{
 printf 'event|%s\n' "$EVENT"
 printf 'import|failed|%s\n' "$cause"
 printf 'affected-batches|%s\n' "$count"
 printf 'restoration|confirmed|%s\n' "$marker"
 printf 'prior-event|EV-OLD|CAUSE-OLD|REST-OLD\n'
} > "$LEVEL_HOME/data/incident-dossier.psv"
readme "Read the self-contained incident dossier for $EVENT. Submit cause|affected-batch-count|restoration-marker using the exact case and pipe separators shown in the records."
finish_level
