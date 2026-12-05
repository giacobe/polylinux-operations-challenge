#!/bin/sh
set -eu
. "$INSTALL_ROOT/resources.sh"; init_level
cause="CAUSE-$(short cause 5)"; marker="REST-$(short restored 6)"
count=$((3 + 0x$(short count 1) % 5))
{
  printf 'time|event|export|step|result|detail\n'
  printf '07:31|EV-OLD|old-list|publish|ok|CAUSE-OLD\n'
  printf '07:42|%s|%s|receive|ok|delivered-to-server\n' "$EVENT" "$SHOW"
  printf '07:47|%s|%s|validate|failed|%s\n' "$EVENT" "$SHOW" "$cause"
  printf '07:48|%s|%s|publish|skipped|downstream-of-validation\n' "$EVENT" "$SHOW"
} > "$LEVEL_HOME/data/import-events.psv"
{
  printf 'batch_id,event,export,impact\n'
  i=1
  while [ "$i" -le "$count" ]; do
    printf 'B%03d,%s,%s,scanner-list-not-updated\n' "$i" "$EVENT" "$SHOW"
    i=$((i + 1))
  done
  printf 'B900,EV-OLD,old-list,scanner-list-not-updated\n'
  printf 'B901,%s,preview-list,test-only\n' "$EVENT"
} > "$LEVEL_HOME/data/batch-impact.csv"
{
  printf 'time|event|export|check|result|marker\n'
  printf '09:02|EV-OLD|old-list|scanner-feed|ready|REST-OLD\n'
  printf '09:14|%s|%s|scanner-feed|ready|%s\n' "$EVENT" "$SHOW" "$marker"
  printf '09:15|%s|preview-list|scanner-feed|test-only|REST-PREVIEW\n' "$EVENT"
} > "$LEVEL_HOME/data/restoration-check.psv"
cat > "$LEVEL_HOME/data/closeout-request.eml" <<EOF
From: ticket-manager@harborhall.example
To: on-call-it@harborhall.example
Date: $currentDate 09:20:00 +0000
Subject: Closeout for tonight's scanner problem

Please report the first failed import code, the number of ticket-list
batches affected for event $EVENT and export $SHOW, and the marker from
the successful production scanner-feed check. Do not count preview or
previous-show records. We need one line for the handoff to the door team.

-- Mara Chen, Ticket Manager
EOF
readme "The ticket manager asks for a closeout. Read data/closeout-request.eml and correlate data/import-events.psv, data/batch-impact.csv, and data/restoration-check.psv for event $EVENT and export $SHOW. Submit first-failure-code|affected-batch-count|restoration-marker exactly, with uppercase codes and pipe separators. All evidence needed is in this level."
finish_level
