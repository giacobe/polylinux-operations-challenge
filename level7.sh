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
printf 'preview|EV-OLD|obsolete\nscanner-a|%s|production\nscanner-b|%s|production\n' "$EVENT" "$EVENT" > "$LEVEL_HOME/data/roles.psv"
finish_level
if [ "${SKIP_LIVE:-0}" != 1 ]; then
  for role in preview scanner-a scanner-b; do
    su "$levelToBuild" -c "$LEVEL_HOME/data/launch-$role.sh" >/dev/null 2>&1 &
  done
fi
readme 'Inspect data/roles.psv and the live processes. Stop only the obsolete preview worker; preserve both production scanner workers. Run operations-validate and submit its 16-character lowercase hexadecimal code.'
finish_level
