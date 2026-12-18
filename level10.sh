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
    printf 'B%03d,%s,%s,station-list-not-updated\n' "$i" "$EVENT" "$SHOW"
    i=$((i + 1))
  done
  printf 'B900,EV-OLD,old-list,station-list-not-updated\n'
  printf 'B901,%s,preview-list,test-only\n' "$EVENT"
} > "$LEVEL_HOME/data/batch-impact.csv"
{
  printf 'time|event|export|check|result|marker\n'
  printf '09:02|EV-OLD|old-list|service-feed|ready|REST-OLD\n'
  printf '09:14|%s|%s|service-feed|ready|%s\n' "$EVENT" "$SHOW" "$marker"
  printf '09:15|%s|preview-list|service-feed|test-only|REST-PREVIEW\n' "$EVENT"
} > "$LEVEL_HOME/data/restoration-check.psv"
cat > "$LEVEL_HOME/data/closeout-request.eml" <<EOF
From: operations-lead@$DOMAIN
To: on-call-it@$DOMAIN
Date: $currentDate 09:20:00 +0000
Subject: Closeout for the $LIST_LABEL station problem

Please report the first failed import code, the number of $LIST_LABEL
batches affected for event $EVENT and export $SHOW, and the marker from
the successful production $SERVICE_LABEL check. Do not count $PREVIEW_LABEL
or previous-activity records. We need one line for the $LOCATION team.

-- Mara Chen, $LEAD_ROLE
EOF
readme "The $LEAD_ROLE asks for a closeout. Read data/closeout-request.eml and correlate data/import-events.psv, data/batch-impact.csv, and data/restoration-check.psv for event $EVENT and export $SHOW. Submit first-failure-code|affected-batch-count|restoration-marker exactly, with uppercase codes and pipe separators. All evidence needed is in this level."
finish_level
