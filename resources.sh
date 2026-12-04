#!/bin/sh
die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }
required() { command -v "$1" >/dev/null 2>&1 || die "missing command: $1"; }
derive() { printf '%s:%s' "$level_HASH" "$1" | sha256sum | cut -c 1-64; }
short() { derive "$1" | cut -c "1-$2"; }
case_hash() { printf '%s%s%s%s' "$USER_ID" "$currentDate" "$SYSTEM_PASSWORD" "${LEVEL_PASSWORD_ROOT}Case" | sha256sum | cut -c 1-64; }
case_value() { printf '%s:%s' "$CASE_HASH" "$1" | sha256sum | cut -c "1-$2"; }
exercise_code() { raw=$(printf '%s' "$currentDate" | tr -d '-'); awk -v n="$raw" 'BEGIN { printf "%X", n + 0 }'; }
init_level() {
    mkdir -p "$LEVEL_HOME/data" "$LEVEL_HOME/work"
    EVENT="EV-$(case_value event 6)"
    SHOW="show-$(case_value show 8)"
    export EVENT SHOW
}
readme() {
    {
      printf '%s\n' '****************************************'
      printf '* LAB 12: CONCERT ADMISSION           *\n'
      printf '* %-36.36s *\n' "Level $levelnumber | Exercise code: $(exercise_code)"
      printf '%s\n' '****************************************'
      printf 'Event: %s  Bundle: %s\n\n' "$EVENT" "$SHOW"
      printf '%s\n' "$1"
      printf '\nSubmit one exact answer to the external exercise form.\n'
    } > "$LEVEL_HOME/README.txt"
}
finish_level() {
    if [ "${SKIP_OWNERSHIP:-0}" != 1 ]; then
      chown -R "$levelToBuild:$levelToBuild" "$LEVEL_HOME"
      chmod 700 "$LEVEL_HOME"
    fi
}
