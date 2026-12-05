#!/bin/sh
set -eu
. "$INSTALL_ROOT/resources.sh"; init_level
mkdir -p "$LEVEL_HOME/work/intake" "$LEVEL_HOME/work/control"
printf 'event=%s\nexport=%s\nstatus=ready\n' "$EVENT" "$SHOW" > "$LEVEL_HOME/work/intake/admission-list.txt"
printf 'control record: preserve\n' > "$LEVEL_HOME/work/control/keep.txt"
chmod 700 "$LEVEL_HOME/work/intake"
chmod 640 "$LEVEL_HOME/work/intake/admission-list.txt"
chmod 750 "$LEVEL_HOME/work/control"
readme 'The scannerfeed service account is in the group that owns work/intake and its admission-list.txt file. The service cannot traverse intake while its directory mode is 700. Inspect the path and change only work/intake to mode 750. Preserve its group, the file, and the control directory. Run operations-validate and submit its 16-character lowercase hexadecimal code.'
finish_level
if [ "${SKIP_OWNERSHIP:-0}" != 1 ]; then
  chgrp scannerfeed "$LEVEL_HOME/work/intake" "$LEVEL_HOME/work/intake/admission-list.txt"
  chmod 711 "$LEVEL_HOME"
fi
