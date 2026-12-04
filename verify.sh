#!/bin/sh
# Source-only reference solver. Never package this file in the client VM.
set -eu
root=${CASE_ROOT:-/home}

printf '1 %s\n' "$(sed -n 's/^Incident: //p' "$root/level1/data/inbox/current/incident-brief.txt")"
printf '2 %s\n' "$(find "$root/level2/data/bundles" -type f -name '*.bundle' -exec grep -l '^status=received$' {} + | while IFS= read -r f; do grep -q '^event=EV-' "$f" && printf '%s\n' "$f"; done | sed "s|$root/level2/data/bundles/||" | grep '^staging-')"
event=$(sed -n 's/^Event: //p' "$root/level1/data/inbox/current/incident-brief.txt")
tx=$(awk -F '|' -v e="$event" '$1==e && $3=="scanner-publish-missing" {print $2}' "$root/level3/data/scanner-sync.psv")
awk -F '|' -v e="$event" -v t="$tx" '$1==e && $2==t && $3=="FAILED" {print "3 " $2 "|" $4; exit}' "$root/level3/data/import-journal.psv"
tar -xOzf "$root/level4/data/manifests.tar.gz" manifests/approved.txt | sed -n 's/^revision=/4 /p'

manifest="$root/level5/data/approved-manifest.txt"
sed -n 's/^move=//p' "$manifest" | while IFS= read -r name; do
  path=$(find "$root/level5/work/staging" "$root/level5/work/quarantine" -type f -name "$name" -print)
  [ -n "$path" ] || exit 1
  su level5 -c "mv '$path' '$root/level5/work/intake/'"
done
printf '5 %s\n' "$(su level5 -c operations-validate)"

su level6 -c "chmod 750 '$root/level6/work/intake'"
printf '6 %s\n' "$(su level6 -c operations-validate)"

su level7 -c "kill $(cat "$root/level7/data/preview.pid")"
printf '7 %s\n' "$(su level7 -c operations-validate)"

port=$(awk -F '|' '$1=="production" {print $2}' "$root/level8/data/service-map.psv")
body=$(curl -fsS "http://127.0.0.1:$port/")
code=$(printf '%s\n' "$body" | sed -n 's/^code=//p')
status=$(curl -s -o /dev/null -w '%{http_code}' "http://127.0.0.1:$port/")
printf '8 %s|%s|%s\n' "$port" "$status" "$code"

cat > "$root/level9/work/audit.sh" <<'EOF'
#!/bin/sh
[ "$#" -eq 1 ] && [ -r "$1/batches.csv" ] || exit 2
awk -F, '$2=="valid" {v++} $2=="canceled" {c++} END {printf "%d|%d\n", v, c}' "$1/batches.csv"
EOF
chmod 755 "$root/level9/work/audit.sh"
printf '9 %s\n' "$(su level9 -c operations-validate)"

awk -F '|' '$1=="import" {cause=$3} $1=="affected-batches" {count=$2} $1=="restoration" {marker=$3} END {print "10 " cause "|" count "|" marker}' "$root/level10/data/incident-dossier.psv"
