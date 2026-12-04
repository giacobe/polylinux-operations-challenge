#!/bin/sh
set -eu
. "$INSTALL_ROOT/resources.sh"; init_level
tx="TX-$(short transaction 6)"; error="E-$(short error 4)"
{
  printf 'EV-OLD|TX-OLD|FAILED|E-OLD\n'
  printf '%s|%s|START|none\n' "$EVENT" "$tx"
  printf '%s|TX-DECOY|FAILED|E-OTHER\n' "$EVENT"
  printf '%s|%s|FAILED|%s\n' "$EVENT" "$tx" "$error"
  printf '%s|%s|RETRY|E-LATE\n' "$EVENT" "$tx"
} > "$LEVEL_HOME/data/import-journal.psv"
printf '%s|%s|scanner-publish-missing\n%s|TX-DECOY|dry-run-only\n' "$EVENT" "$tx" "$EVENT" > "$LEVEL_HOME/data/scanner-sync.psv"
readme "Correlate data/scanner-sync.psv with data/import-journal.psv for event $EVENT. Report the failed transaction tied to the missing scanner publication and its first causal error as TX-ID|E-CODE. Preserve uppercase and the pipe."
finish_level
