#!/bin/sh
set -eu
. "$INSTALL_ROOT/resources.sh"; init_level
port=$((18000 + 0x$(short port 3) % 1000))
oldport=$((port + 1000))
mkdir -p "$LEVEL_HOME/data/production" "$LEVEL_HOME/data/preview"
printf 'venue=Harbor Hall\nevent=%s\nexport=%s\nscanner-feed=ready\ncode=%s\n' "$EVENT" "$SHOW" "$(short event-code 10)" > "$LEVEL_HOME/data/production/index.html"
printf 'venue=Harbor Hall\nevent=EV-OLD\nexport=old-list\nscanner-feed=preview\ncode=STALE\n' > "$LEVEL_HOME/data/preview/index.html"
printf 'listener|port|purpose\nfeed-east|%s|admission feed\nfeed-west|%s|admission feed\n' "$port" "$oldport" > "$LEVEL_HOME/data/service-map.psv"
if [ "${SKIP_LIVE:-0}" != 1 ]; then
  httpd -f -p "127.0.0.1:$port" -h "$LEVEL_HOME/data/production" >/dev/null 2>&1 &
  production_pid=$!
  printf '%s\n' "$production_pid" > /run/polylinux-operations/httpd-production.pid
  httpd -f -p "127.0.0.1:$oldport" -h "$LEVEL_HOME/data/preview" >/dev/null 2>&1 &
  preview_pid=$!
  printf '%s\n' "$preview_pid" > /run/polylinux-operations/httpd-preview.pid
  sleep 1
  kill -0 "$production_pid" 2>/dev/null || die 'production admission feed did not start'
  kill -0 "$preview_pid" 2>/dev/null || die 'preview admission feed did not start'
fi
readme "The server has two local admission feeds, one still serving an older show. Inspect data/service-map.psv and use ss to confirm the TCP listeners. Query each candidate over 127.0.0.1 with curl and identify the feed for event $EVENT and export $SHOW. Submit port|HTTP-status|code, keeping the pipe separators, decimal port and status, and lowercase code."
finish_level
