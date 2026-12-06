#!/bin/sh
# Source-only reference solver. Never package this file in the client VM.
set -eu
root=${CASE_ROOT:-/home}
slot_for_stage() {
  wanted=$1
  for slot in 1 2 3 4 5 6 7 8 9 10; do
    if [ -n "${CASE_ROOT:-}" ]; then
      actual=$(cat "$root/level$slot/.stage-id")
    else
      actual=$(cat "/etc/polylinux-operations/stages/level$slot")
    fi
    [ "$actual" != "$wanted" ] || { printf 'level%s\n' "$slot"; return; }
  done
  exit 1
}
for stage in 1 2 3 4 5 6 7 8 9 10; do
  eval "l$stage=$(slot_for_stage "$stage")"
done

level_value() {
  eval "target=\$l$1"
  grep -o "$2" "$root/$target/README.txt" | head -n 1
}

solve_stages() {
# 1: identify the ticket manager's current scanner email, then read the IT issue.
mail=
for candidate in "$root"/level1/data/mail/inbox/*.eml; do
  if grep -q '^Subject: Entrance scanners still show yesterday' "$candidate"; then
    [ -z "$mail" ] || { echo 'multiple Level 1 scanner emails' >&2; exit 1; }
    mail=$candidate
  fi
done
[ -n "$mail" ] || { echo 'Level 1 scanner email missing' >&2; exit 1; }
printf '1 %s\n' "$(grep -o 'INC-[0-9a-f]*' "$mail" | head -n 1)"

# 2: match all four receipt fields, independently of the directory name.
event=$(level_value 2 'EV-[0-9a-f]*')
export_id=$(level_value 2 'list-[0-9a-f]*')
found=
for candidate in $(find "$root/$l2/data/exports" -type f -name '*.receipt' | LC_ALL=C sort); do
  if grep -q "^Event ID: $event$" "$candidate" &&
     grep -q "^Export ID: $export_id$" "$candidate" &&
     grep -q '^Scanner channel: production$' "$candidate" &&
     grep -q '^Delivery status: received$' "$candidate"; then
    [ -z "$found" ] || { echo 'multiple Level 2 receipts' >&2; exit 1; }
    found=$candidate
  fi
done
[ -n "$found" ] || { echo 'Level 2 receipt missing' >&2; exit 1; }
printf '2 %s\n' "${found#"$root/$l2/data/exports/"}"

# 3: join scanner status to the first failure in its import transaction.
event=$(level_value 3 'EV-[0-9a-f]*')
export_id=$(level_value 3 'list-[0-9a-f]*')
tx=$(awk -F '|' -v e="$event" -v x="$export_id" '$1==e && $2==x && $4=="production-publication-missing" {print $3}' "$root/$l3/data/scanner-sync.psv")
[ -n "$tx" ] || { echo 'Level 3 transaction missing' >&2; exit 1; }
awk -F '|' -v e="$event" -v x="$export_id" -v t="$tx" '$2==e && $3==x && $4==t && $6=="failed" {print "3 " t "|" $7; exit}' "$root/$l3/data/import-journal.psv"

# 4: inspect archived records and select the one approved for production.
event=$(level_value 4 'EV-[0-9a-f]*')
export_id=$(level_value 4 'list-[0-9a-f]*')
archive="$root/$l4/data/ticket-list-history.tar.gz"
revision=
for member in $(tar -tzf "$archive" | grep '^reviews/.*\.txt$'); do
  record=$(tar -xOzf "$archive" "$member")
  if printf '%s\n' "$record" | grep -q "^Event: $event$" &&
     printf '%s\n' "$record" | grep -q "^Ticket-list export: $export_id$" &&
     printf '%s\n' "$record" | grep -q '^Review: approved$' &&
     printf '%s\n' "$record" | grep -q '^Scanner channel: production$'; then
    [ -z "$revision" ] || { echo 'multiple Level 4 records' >&2; exit 1; }
    revision=$(printf '%s\n' "$record" | sed -n 's/^Revision: //p')
  fi
done
[ -n "$revision" ] || { echo 'Level 4 revision missing' >&2; exit 1; }
printf '4 %s\n' "$revision"

# 5: apply only approved moves as the learner account.
sed -n 's/^Move to intake: //p' "$root/$l5/data/approved-file-list.txt" | while IFS= read -r name; do
  source_path=$(find "$root/$l5/work/staging" "$root/$l5/work/quarantine" -type f -name "$name" -print)
  [ -n "$source_path" ] || exit 1
  su $l5 -c "mv '$source_path' '$root/$l5/work/intake/'"
done
printf '5 %s\n' "$(su $l5 -c operations-validate)"

# 6: repair only the directory and prove the service account can read.
su $l6 -c "chmod 750 '$root/$l6/work/intake'"
su scannerfeed -c "cat '$root/$l6/work/intake/admission-list.txt'" >/dev/null
printf '6 %s\n' "$(su $l6 -c operations-validate)"

# 7: stop only the worker tied to the previous event.
role=$(awk -F '|' '$2=="EV-OLD" {print $1}' "$root/$l7/data/roles.psv")
[ -n "$role" ] || { echo 'Level 7 worker missing' >&2; exit 1; }
su $l7 -c "kill $(cat "$root/$l7/data/$role.pid")"
printf '7 %s\n' "$(su $l7 -c operations-validate)"

# 8: query every advertised listener and select the current event/export.
event=$(level_value 8 'EV-[0-9a-f]*')
export_id=$(level_value 8 'list-[0-9a-f]*')
while IFS='|' read -r label port purpose; do
  case "$port" in ''|port) continue ;; esac
  body=$(curl -fsS "http://127.0.0.1:$port/")
  if printf '%s\n' "$body" | grep -q "^event=$event$" &&
     printf '%s\n' "$body" | grep -q "^export=$export_id$"; then
    code=$(printf '%s\n' "$body" | sed -n 's/^code=//p')
    status=$(curl -s -o /dev/null -w '%{http_code}' "http://127.0.0.1:$port/")
    printf '8 %s|%s|%s\n' "$port" "$status" "$code"
  fi
done < "$root/$l8/data/service-map.psv"

# 9: implement a general POSIX audit over each directory's named event.
cat > "$root/$l9/work/audit.sh" <<'EOF'
#!/bin/sh
[ "$#" -eq 1 ] && [ -r "$1/event.txt" ] && [ -r "$1/batches.csv" ] || exit 2
event=$(cat "$1/event.txt")
awk -F, -v e="$event" '$3==e && $2=="valid" {v++} $3==e && $2=="canceled" {c++} END {printf "%d|%d\n", v, c}' "$1/batches.csv"
EOF
chown $l9:$l9 "$root/$l9/work/audit.sh"
chmod 755 "$root/$l9/work/audit.sh"
printf '9 %s\n' "$(su $l9 -c operations-validate)"

# 10: correlate three independent records for this event and export.
event=$(level_value 10 'EV-[0-9a-f]*')
export_id=$(level_value 10 'list-[0-9a-f]*')
cause=$(awk -F '|' -v e="$event" -v x="$export_id" '$2==e && $3==x && $4=="validate" && $5=="failed" {print $6}' "$root/$l10/data/import-events.psv")
count=$(awk -F, -v e="$event" -v x="$export_id" '$2==e && $3==x && $4=="scanner-list-not-updated" {n++} END {print n+0}' "$root/$l10/data/batch-impact.csv")
marker=$(awk -F '|' -v e="$event" -v x="$export_id" '$2==e && $3==x && $4=="scanner-feed" && $5=="ready" {print $6}' "$root/$l10/data/restoration-check.psv")
printf '10 %s|%s|%s\n' "$cause" "$count" "$marker"
}

stage_answers=$(solve_stages)
for slot in 1 2 3 4 5 6 7 8 9 10; do
  if [ -n "${CASE_ROOT:-}" ]; then
    stage=$(cat "$root/level$slot/.stage-id")
  else
    stage=$(cat "/etc/polylinux-operations/stages/level$slot")
  fi
  answer=$(printf '%s\n' "$stage_answers" | awk -v s="$stage" '$1==s {sub(/^[^ ]+ /, ""); print; exit}')
  [ -n "$answer" ] || { echo "missing answer for stage $stage" >&2; exit 1; }
  printf '%s %s\n' "$slot" "$answer"
done
