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
    levelPassword="${LEVEL_PASSWORD_ROOT}${levelnumber}"
    level_HASH=$(printf '%s%s%s%s' "$USER_ID" "$currentDate" "$SYSTEM_PASSWORD" "$levelPassword" | sha256sum | cut -c 1-64)
    export levelnumber levelToBuild LEVEL_HOME levelPassword level_HASH
    mkdir -p "$LEVEL_HOME"
    sh "$INSTALL_ROOT/$levelToBuild.sh"
    levelnumber=$((levelnumber + 1))
  done
}

snapshot() {
  ( cd "$1"; find . -type f -print | LC_ALL=C sort | while IFS= read -r file; do
      printf '%s|' "$file"; sha256sum "$file" | cut -c 1-64
    done )
}

generate learner@example.edu 2026-12-03 "$test_root/case"
snapshot "$test_root/case" > "$test_root/first"
generate learner@example.edu 2026-12-03 "$test_root/case"
snapshot "$test_root/case" > "$test_root/second"
cmp "$test_root/first" "$test_root/second"
generate another@example.edu 2026-12-03 "$test_root/other"
snapshot "$test_root/other" > "$test_root/changed"
if cmp -s "$test_root/first" "$test_root/changed"; then die 'learner variation missing'; fi
generate learner@example.edu 2026-12-04 "$test_root/next-date"
snapshot "$test_root/next-date" > "$test_root/changed-date"
if cmp -s "$test_root/first" "$test_root/changed-date"; then die 'date variation missing'; fi
printf 'Seed fixture tests passed.\n'
