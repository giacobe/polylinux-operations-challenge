#!/bin/sh
# Source-only deterministic fixture test. No accounts, services, or VM changes.
set -eu
cd "$(dirname "$0")"
INSTALL_ROOT=$(pwd); export INSTALL_ROOT
. "$INSTALL_ROOT/resources.sh"
test_root=$(mktemp -d "${TMPDIR:-/tmp}/lab12-seeds.XXXXXX")
case "$test_root" in /tmp/lab12-seeds.*|"${TMPDIR:-/tmp}"/lab12-seeds.*) ;; *) die 'unsafe test root' ;; esac
trap 'rm -rf "$test_root"' EXIT HUP INT TERM

generate() {
  USER_ID=$1; currentDate=$2; CASE_ROOT=$3
  SYSTEM_PASSWORD=exercisePassword; LEVEL_PASSWORD_ROOT=levelPassword
  SKIP_OWNERSHIP=1; SKIP_LIVE=1
  export USER_ID currentDate CASE_ROOT SYSTEM_PASSWORD LEVEL_PASSWORD_ROOT SKIP_OWNERSHIP SKIP_LIVE
  CASE_HASH=$(case_hash); export CASE_HASH
  rm -rf "$CASE_ROOT"
  mkdir -p "$CASE_ROOT"
  levelnumber=1
  while [ "$levelnumber" -le 10 ]; do
    levelToBuild="level$levelnumber"; LEVEL_HOME="$CASE_ROOT/$levelToBuild"
    stage=$(stage_for_slot "$levelnumber")
    levelPassword="${LEVEL_PASSWORD_ROOT}${stage}"
    level_HASH=$(printf '%s%s%s%s' "$USER_ID" "$currentDate" "$SYSTEM_PASSWORD" "$levelPassword" | sha256sum | cut -c 1-64)
    export levelnumber levelToBuild LEVEL_HOME levelPassword level_HASH
    mkdir -p "$LEVEL_HOME"
    printf '%s\n' "$stage" > "$LEVEL_HOME/.stage-id"
    sh "$INSTALL_ROOT/level$stage.sh"
    levelnumber=$((levelnumber + 1))
  done
}

snapshot() {
  ( cd "$1"; find . -type f -print | LC_ALL=C sort | while IFS= read -r file; do
      printf '%s|' "$file"; sha256sum "$file" | cut -c 1-64
    done )
}

generate learner@example.edu 2026-12-03 "$test_root/case"
[ "$(cat "$test_root/case/level1/.stage-id")" = 1 ]
[ "$(cat "$test_root/case/level10/.stage-id")" = 10 ]
[ "$(cat "$test_root/case"/level*/.stage-id | LC_ALL=C sort -n | tr '\n' ' ')" = '1 2 3 4 5 6 7 8 9 10 ' ]
first_order=$(cat "$test_root/case"/level*/.stage-id | tr '\n' ' ')
for n in 1 2 3 4 5 6 7 8 9 10; do
  awk 'length($0)!=80 {exit 1}' "$test_root/case/level$n/README.txt"
  grep -q 'Exercise code:' "$test_root/case/level$n/README.txt"
done
[ "$(find "$test_root/case/level1/data/mail/inbox" -type f -name '*.eml' | wc -l)" -eq 6 ]
[ "$(find "$test_root/case/level1/data/mail/archive" -type f -name '*.eml' | wc -l)" -eq 3 ]
receipt_slot=
for slot in 2 3 4 5 6 7 8 9; do
  [ "$(cat "$test_root/case/level$slot/.stage-id")" != 2 ] || receipt_slot=$slot
done
[ -n "$receipt_slot" ]
case_event="EV-$(case_value event 6)"
case_export="list-$(case_value show 8)"
matching_receipts=0
for receipt in $(find "$test_root/case/level$receipt_slot/data/exports" -type f -name '*.receipt'); do
  if grep -q "^Event ID: $case_event$" "$receipt" &&
     grep -q "^Export ID: $case_export$" "$receipt" &&
     grep -q '^Scanner channel: production$' "$receipt" &&
     grep -q '^Delivery status: received$' "$receipt"; then
    matching_receipts=$((matching_receipts + 1))
  fi
done
[ "$matching_receipts" -eq 1 ]
snapshot "$test_root/case" > "$test_root/first"
generate learner@example.edu 2026-12-03 "$test_root/case"
second_order=$(cat "$test_root/case"/level*/.stage-id | tr '\n' ' ')
[ "$first_order" = "$second_order" ]
snapshot "$test_root/case" > "$test_root/second"
cmp "$test_root/first" "$test_root/second"
generate another@example.edu 2026-12-03 "$test_root/other"
snapshot "$test_root/other" > "$test_root/changed"
if cmp -s "$test_root/first" "$test_root/changed"; then die 'learner variation missing'; fi
generate learner@example.edu 2026-12-04 "$test_root/next-date"
changed_order=$(cat "$test_root/next-date"/level*/.stage-id | tr '\n' ' ')
[ "$first_order" != "$changed_order" ] || die 'ordering variation missing'
snapshot "$test_root/next-date" > "$test_root/changed-date"
if cmp -s "$test_root/first" "$test_root/changed-date"; then die 'date variation missing'; fi
printf 'Seed fixture tests passed.\n'
