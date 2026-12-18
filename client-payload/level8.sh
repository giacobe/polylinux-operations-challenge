#!/bin/sh
set -eu
. "$INSTALL_ROOT/resources.sh"; init_level
port=$((18000 + 0x$(short port 3) % 1000))
oldport=$((port + 1000))
mkdir -p "$LEVEL_HOME/data/production" "$LEVEL_HOME/data/preview"
printf 'organization=%s\nactivity=%s\nlist=%s\nevent=%s\nexport=%s\nservice-feed=ready\ncode=%s\n' "$ORG" "$ACT" "$LIST_LABEL" "$EVENT" "$SHOW" "$(short event-code 10)" > "$LEVEL_HOME/data/production/index.html"
printf 'organization=%s\nactivity=Previous activity\nlist=%s\nevent=EV-OLD\nexport=old-list\nservice-feed=preview\ncode=STALE\n' "$ORG" "$LIST_LABEL" > "$LEVEL_HOME/data/preview/index.html"
printf 'listener|port|purpose\nfeed-a|%s|%s\nfeed-b|%s|%s\n' "$port" "$SERVICE_LABEL" "$oldport" "$SERVICE_LABEL" > "$LEVEL_HOME/data/service-map.psv"
if [ "${SKIP_LIVE:-0}" != 1 ]; then
  httpd -f -p "127.0.0.1:$port" -h "$LEVEL_HOME/data/production" >/dev/null 2>&1 &
  production_pid=$!
  printf '%s\n' "$production_pid" > /run/polylinux-operations/httpd-production.pid
  httpd -f -p "127.0.0.1:$oldport" -h "$LEVEL_HOME/data/preview" >/dev/null 2>&1 &
  preview_pid=$!
  printf '%s\n' "$preview_pid" > /run/polylinux-operations/httpd-preview.pid
  sleep 1
  kill -0 "$production_pid" 2>/dev/null || die 'production service feed did not start'
  kill -0 "$preview_pid" 2>/dev/null || die 'preview service feed did not start'
fi
readme "The server has two local $SERVICE_LABEL listeners, one still serving an older activity. Inspect data/service-map.psv and use ss to confirm the TCP listeners. Query each candidate over 127.0.0.1 with curl and identify the feed for event $EVENT and export $SHOW. Submit port|HTTP-status|code, keeping the pipe separators, decimal port and status, and lowercase code."
finish_level
