#!/bin/sh
# Stage the exact client files for Builder2 script 03 --payload-subdir.
set -eu
cd "$(dirname "$0")"
mkdir -p client-payload
while IFS= read -r file || [ -n "$file" ]; do
  [ -n "$file" ] || continue
  case "$file" in /*|*../*|../*|*\\*) echo "unsafe payload path: $file" >&2; exit 1 ;; esac
  [ -f "$file" ] || { echo "missing client file: $file" >&2; exit 1; }
  cp "$file" "client-payload/$file"
  cmp "$file" "client-payload/$file"
done < client-payload-files.txt
for staged in client-payload/* client-payload/.[!.]*; do
  [ -f "$staged" ] || continue
  name=${staged#client-payload/}
  grep -Fxq "$name" client-payload-files.txt || {
    echo "unexpected client file: $name" >&2
    exit 1
  }
done
printf 'Client payload staged and checked.\n'
