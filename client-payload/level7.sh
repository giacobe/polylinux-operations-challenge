#!/bin/sh
set -eu
. "$INSTALL_ROOT/resources.sh"; init_level
mkdir -p "$LEVEL_HOME/data"
for role in preview station-a station-b; do
  cat > "$LEVEL_HOME/data/launch-$role.sh" <<EOF
#!/bin/bash
printf '%s\n' "\$\$" > "$LEVEL_HOME/data/$role.pid"
exec -a "lab12-$role" sleep 36000
EOF
  chmod 755 "$LEVEL_HOME/data/launch-$role.sh"
done
{
  printf 'role|event|list-export|assignment\n'
  printf 'preview|EV-OLD|old-list|%s\n' "$PREVIEW_LABEL"
  printf 'station-a|%s|%s|%s station A\n' "$EVENT" "$SHOW" "$LOCATION"
  printf 'station-b|%s|%s|%s station B\n' "$EVENT" "$SHOW" "$LOCATION"
} > "$LEVEL_HOME/data/roles.psv"
{
  printf 'time|role|event|observation\n'
  printf '08:31|preview|EV-OLD|reopened-old-list\n'
  printf '08:32|station-a|%s|waiting-for-current-list\n' "$EVENT"
  printf '08:33|preview|EV-OLD|reopened-old-list\n'
  printf '08:34|station-b|%s|waiting-for-current-list\n' "$EVENT"
  printf '08:35|preview|EV-OLD|reopened-old-list\n'
} > "$LEVEL_HOME/data/worker-events.psv"
finish_level
if [ "${SKIP_LIVE:-0}" != 1 ]; then
  for role in preview station-a station-b; do
    su "$levelToBuild" -c "$LEVEL_HOME/data/launch-$role.sh" >/dev/null 2>&1 &
  done
fi
readme "Compare data/roles.psv and data/worker-events.psv with the live processes. A leftover $PREVIEW_LABEL worker keeps reopening the previous activity's $LIST_LABEL while the two production station workers are needed for event $EVENT. Stop only that old worker; preserve both production workers. Run operations-validate and submit its 16-character lowercase hexadecimal code."
finish_level
