#!/bin/sh
set -eu
. "$INSTALL_ROOT/resources.sh"; init_level
port=$((18000 + 0x$(short port 3) % 1000))
oldport=$((port + 1000))
mkdir -p "$LEVEL_HOME/data/production" "$LEVEL_HOME/data/preview"
printf 'event=%s\ncode=%s\n' "$EVENT" "$(short event-code 10)" > "$LEVEL_HOME/data/production/index.html"
printf 'event=EV-OLD\ncode=STALE\n' > "$LEVEL_HOME/data/preview/index.html"
printf 'production|%s|%s\npreview|%s|EV-OLD\n' "$port" "$oldport" "$EVENT" > "$LEVEL_HOME/data/service-map.psv"
if [ "${SKIP_LIVE:-0}" != 1 ]; then
  httpd -p "127.0.0.1:$port" -h "$LEVEL_HOME/data/production"
  httpd -p "127.0.0.1:$oldport" -h "$LEVEL_HOME/data/preview"
fi
readme 'Inspect data/service-map.psv and listening TCP sockets with ss. Query the production listener over 127.0.0.1 with curl. Submit port|HTTP-status|event-code, preserving the pipe separators and lowercase code.'
finish_level
