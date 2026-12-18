#!/bin/sh
set -eu
. "$INSTALL_ROOT/resources.sh"; init_level
tx="TX-$(short transaction 6)"; error="E-$(short error 4)"
preview_tx="TX-P$(short preview-transaction 5)"
old_tx="TX-O$(short old-transaction 5)"
{
  printf 'time|event|export|transaction|step|result|detail\n'
  printf '07:31|EV-OLD|old-list|%s|publish|ok|completed\n' "$old_tx"
  printf '07:42|%s|%s|%s|receive|ok|delivery-receipt-written\n' "$EVENT" "$SHOW" "$tx"
  printf '07:44|%s|preview-list|%s|validate|failed|E-PREV\n' "$EVENT" "$preview_tx"
  printf '07:46|%s|%s|%s|unpack|ok|files-staged\n' "$EVENT" "$SHOW" "$tx"
  printf '07:47|%s|%s|%s|validate|failed|%s\n' "$EVENT" "$SHOW" "$tx" "$error"
  printf '07:48|%s|%s|%s|publish|skipped|E-DOWNSTREAM\n' "$EVENT" "$SHOW" "$tx"
  printf '07:54|%s|preview-list|%s|receive|ok|dry-run-only\n' "$EVENT" "$preview_tx"
  printf '08:02|%s|%s|%s|retry|held|E-LATER\n' "$EVENT" "$SHOW" "$tx"
} > "$LEVEL_HOME/data/import-journal.psv"
{
  printf 'event|export|transaction|station-result\n'
  printf 'EV-OLD|old-list|%s|published\n' "$old_tx"
  printf '%s|preview-list|%s|test-only\n' "$EVENT" "$preview_tx"
  printf '%s|%s|%s|production-publication-missing\n' "$EVENT" "$SHOW" "$tx"
} > "$LEVEL_HOME/data/station-sync.psv"
readme "The $LIST_LABEL export reached the server, but the production $TERMINAL_LABEL devices did not receive it. Correlate data/station-sync.psv with data/import-journal.psv using event $EVENT and export $SHOW. Find the first failure in the linked transaction, not a later skipped step or a $PREVIEW_LABEL run. Submit TX-ID|E-CODE exactly, including uppercase and the pipe."
finish_level
