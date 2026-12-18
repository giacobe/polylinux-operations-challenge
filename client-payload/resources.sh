#!/bin/sh
die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }
required() { command -v "$1" >/dev/null 2>&1 || die "missing command: $1"; }
derive() { printf '%s:%s' "$level_HASH" "$1" | sha256sum | cut -c 1-64; }
short() { derive "$1" | cut -c "1-$2"; }
case_hash() { printf '%s%s%s%s' "$USER_ID" "$currentDate" "$SYSTEM_PASSWORD" "${LEVEL_PASSWORD_ROOT}Case" | sha256sum | cut -c 1-64; }
case_value() { printf '%s:%s' "$CASE_HASH" "$1" | sha256sum | cut -c "1-$2"; }
load_theme() {
    theme_index=$((0x$(case_value theme 1)))
    theme_row=$(sed -n "$((theme_index + 1))p" "$INSTALL_ROOT/themes.psv")
    [ -n "$theme_row" ] || die "missing theme profile $theme_index"
    IFS='|' read -r THEME_KEY THEME_TITLE ORG DOMAIN LEAD_ROLE PROGRAM_1 PROGRAM_2 PROGRAM_3 PROGRAM_4 SCHEDULE_LABEL SCHEDULE_TIME LIST_LABEL RECORD_LABEL TERMINAL_LABEL SERVICE_LABEL SOURCE_TEAM SIDE_ISSUE LOCATION PREVIEW_LABEL <<EOF
$theme_row
EOF
    export THEME_KEY THEME_TITLE ORG DOMAIN LEAD_ROLE SCHEDULE_LABEL SCHEDULE_TIME LIST_LABEL RECORD_LABEL TERMINAL_LABEL SERVICE_LABEL SOURCE_TEAM SIDE_ISSUE LOCATION PREVIEW_LABEL
}
# Stable stage identity is separate from the displayed level number. The sort
# suffix makes the order unambiguous even if two hash prefixes collide.
stage_for_slot() {
    slot=$1
    case "$slot" in 1|10) printf '%s\n' "$slot"; return ;; [2-9]) ;; *) die "invalid level slot: $slot" ;; esac
    index=$((slot - 1))
    stage=2
    while [ "$stage" -le 9 ]; do
        key=$(printf '%s:order:%s' "$CASE_HASH" "$stage" | sha256sum | cut -c 1-64)
        printf '%s %s\n' "$key" "$stage"
        stage=$((stage + 1))
    done | LC_ALL=C sort | sed -n "${index}p" | cut -d ' ' -f 2
}
exercise_code() { raw=$(printf '%s' "$currentDate" | tr -d '-'); awk -v n="$raw" 'BEGIN { printf "%X", n + 0 }'; }
init_level() {
    mkdir -p "$LEVEL_HOME/data" "$LEVEL_HOME/work"
    load_theme
    EVENT="EV-$(case_value event 6)"
    SHOW="list-$(case_value show 8)"
    case "$(case_value act 1)" in
      [0-3]) ACT=$PROGRAM_1 ;;
      [4-7]) ACT=$PROGRAM_2 ;;
      [8-b]) ACT=$PROGRAM_3 ;;
      *) ACT=$PROGRAM_4 ;;
    esac
    DOORS=$SCHEDULE_TIME
    export EVENT SHOW ACT DOORS
}
render_box_file() {
    input=$1 output=$2
    awk '
      BEGIN { width=76; for (i=1;i<=80;i++) border=border "*"; print border }
      function boxed(s, cut, i) {
        if (s=="") { printf "* %-76s *\n", ""; return }
        while (length(s)>width) {
          cut=width
          for (i=width+1;i>1;i--) if (substr(s,i,1)==" ") { cut=i-1; break }
          printf "* %-76s *\n", substr(s,1,cut)
          s=substr(s,cut+1); sub(/^[[:space:]]+/,"",s)
        }
        printf "* %-76s *\n", s
      }
      { boxed($0) }
      END { print border }
    ' "$input" > "$output"
}
readme() {
    raw="$LEVEL_HOME/.README.raw.$$"
    {
      printf 'LAB 12: %s\n' "$THEME_TITLE"
      printf 'Level %s | Exercise code: %s\n\n' "$levelnumber" "$(exercise_code)"
      printf 'You are the on-call IT operator for %s.\n' "$ORG"
      printf 'Event: %s | Activity: %s | %s: %s | Date: %s\n' "$EVENT" "$ACT" "$SCHEDULE_LABEL" "$DOORS" "$currentDate"
      printf '%s export: %s\n\n' "$LIST_LABEL" "$SHOW"
      printf '%s\n' "$1"
      printf '\nSubmit one exact answer to the external exercise form.\n'
    } > "$raw"
    render_box_file "$raw" "$LEVEL_HOME/README.txt"
    rm -f "$raw"
}
finish_level() {
    if [ "${SKIP_OWNERSHIP:-0}" != 1 ]; then
      chown -R "$levelToBuild:$levelToBuild" "$LEVEL_HOME"
      chmod 700 "$LEVEL_HOME"
    fi
}
