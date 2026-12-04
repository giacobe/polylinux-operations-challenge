#!/bin/sh
set -eu
. "$INSTALL_ROOT/resources.sh"; init_level
mkdir -p "$LEVEL_HOME/work/intake" "$LEVEL_HOME/work/control"
printf 'event=%s\nstatus=ready\n' "$EVENT" > "$LEVEL_HOME/work/intake/admission.txt"
printf 'control record: preserve\n' > "$LEVEL_HOME/work/control/keep.txt"
chmod 700 "$LEVEL_HOME/work/intake"
chmod 640 "$LEVEL_HOME/work/intake/admission.txt"
chmod 750 "$LEVEL_HOME/work/control"
readme 'The assigned scanner group needs directory listing and traversal. Change only work/intake from mode 700 to 750. Preserve the file and control directory. Run operations-validate and submit its 16-character lowercase hexadecimal code.'
finish_level
