#!/bin/sh
set -eu
. "$INSTALL_ROOT/resources.sh"; init_level
for set in one two three; do
  mkdir -p "$LEVEL_HOME/data/$set"
  printf '%s\n' "$EVENT" > "$LEVEL_HOME/data/$set/event.txt"
  count=$((12 + 0x$(short "$set-count" 1) % 8))
  offset=$((0x$(short "$set-offset" 1) % 4))
  {
    printf '%s_id,status,event\n' "$RECORD_LABEL"
    i=1
    while [ "$i" -le "$count" ]; do
      case $(((i + offset) % 4)) in
        0) status=canceled ;; 1|2) status=valid ;; 3) status=void ;;
      esac
      row_event=$EVENT
      [ $((i % 5)) -ne 0 ] || row_event=EV-OLD
      printf 'T%03d,%s,%s\n' "$i" "$status" "$row_event"
      i=$((i + 1))
    done
  } > "$LEVEL_HOME/data/$set/batches.csv"
done
cat > "$LEVEL_HOME/data/audit-spec.txt" <<EOF
Create executable work/audit.sh using #!/bin/sh. It accepts one directory
argument. Read that directory's event.txt and batches.csv. Count only rows
for the named event whose status is valid or canceled; ignore void rows,
other events, and the header. Print valid_count|canceled_count to stdout,
with no spaces or extra text. Exit 0 when both files are readable; exit 2
with no stdout when either file is missing. The script must handle a new
directory with the same $LIST_LABEL format, not only the supplied examples.
EOF
readme "Read data/audit-spec.txt and implement executable work/audit.sh. It should audit any directory with the documented $LIST_LABEL files. Run operations-validate and submit its 16-character lowercase hexadecimal state code. That command captures behavior on several inputs and gives no correctness feedback."
finish_level
