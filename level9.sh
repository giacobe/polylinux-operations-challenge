#!/bin/sh
set -eu
. "$INSTALL_ROOT/resources.sh"; init_level
for set in one two; do mkdir -p "$LEVEL_HOME/data/$set"; done
printf 'A01,valid\nA02,canceled\nA03,valid\n' > "$LEVEL_HOME/data/one/batches.csv"
printf 'B01,valid\nB02,valid\nB03,canceled\nB04,valid\n' > "$LEVEL_HOME/data/two/batches.csv"
cat > "$LEVEL_HOME/data/audit-spec.txt" <<'EOF'
Create executable work/audit.sh. It accepts one directory argument, reads
that directory's batches.csv, and prints valid_count|canceled_count.
Exit 0 when the file exists and is readable; exit 2 otherwise.
Do not hardcode the sample counts: the audit must work on a fresh input.
EOF
readme 'Read data/audit-spec.txt. Implement executable work/audit.sh. Run operations-validate and submit its 16-character lowercase hexadecimal state code. The command captures script behavior on multiple inputs and gives no correctness feedback.'
finish_level
