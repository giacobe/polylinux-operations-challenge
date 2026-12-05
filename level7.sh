#!/bin/sh
set -eu
. "$INSTALL_ROOT/resources.sh"; init_level
mkdir -p "$LEVEL_HOME/data"
for role in preview scanner-a scanner-b; do
  cat > "$LEVEL_HOME/data/launch-$role.sh" <<EOF
#!/bin/bash
printf '%s\n' "\$\$" > "$LEVEL_HOME/data/$role.pid"
exec -a "lab12-$role" sleep 36000
EOF
  chmod 755 "$LEVEL_HOME/data/launch-$role.sh"
done
{
  printf 'role|event|ticket-list|assignment\n'
  printf 'preview|EV-OLD|old-list|rehearsal\n'
  printf 'scanner-a|%s|%s|entrance-east\n' "$EVENT" "$SHOW"
  printf 'scanner-b|%s|%s|entrance-west\n' "$EVENT" "$SHOW"
} > "$LEVEL_HOME/data/roles.psv"
{
  printf 'time|role|event|observation\n'
  printf '08:31|preview|EV-OLD|reopened-old-list\n'
  printf '08:32|scanner-a|%s|waiting-for-current-list\n' "$EVENT"
  printf '08:33|preview|EV-OLD|reopened-old-list\n'
  printf '08:34|scanner-b|%s|waiting-for-current-list\n' "$EVENT"
  printf '08:35|preview|EV-OLD|reopened-old-list\n'
} > "$LEVEL_HOME/data/worker-events.psv"
finish_level
if [ "${SKIP_LIVE:-0}" != 1 ]; then
  for role in preview scanner-a scanner-b; do
    su "$levelToBuild" -c "$LEVEL_HOME/data/launch-$role.sh" >/dev/null 2>&1 &
  done
fi
readme "Compare data/roles.psv and data/worker-events.psv with the live processes. A leftover rehearsal worker keeps reopening the previous show's ticket list while the two entrance scanner workers are needed for event $EVENT. Stop only that rehearsal worker; preserve both entrance workers. Run operations-validate and submit its 16-character lowercase hexadecimal code."
finish_level
