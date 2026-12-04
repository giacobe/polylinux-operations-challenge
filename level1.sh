#!/bin/sh
set -eu
. "$INSTALL_ROOT/resources.sh"; init_level
incident="INC-$(short incident 8)"
mkdir -p "$LEVEL_HOME/data/inbox/current" "$LEVEL_HOME/data/inbox/archive"
printf 'Event: %s\nIncident: %s\nAlert: scanner feed has yesterday\047s admission list.\n' "$EVENT" "$incident" > "$LEVEL_HOME/data/inbox/current/incident-brief.txt"
printf 'Event: EV-OLD\nIncident: INC-CLOSED\n' > "$LEVEL_HOME/data/inbox/archive/incident-brief.txt"
readme 'Find the current incident brief beneath data/inbox. Submit its exact INC- identifier, including the hyphen and uppercase letters.'
finish_level
