# Lab 12: Linux Operations Challenge

The participant is the on-call IT operator examining a fictional service
server. Ten independent level accounts represent stages of one incident.
Sixteen curated settings are defined in `themes.psv`: concert admission,
movie premiere, marathon check-in, museum opening, restaurant delivery,
hotel arrivals, library pickup, airline baggage, food pickup, amusement
park reservations, conference registration, pharmacy pickup, animal
shelter appointments, election supply logistics, warehouse shipping, and
bike-share reservations. The exercise varies the setting, IDs, activity,
filenames, ports, and answer evidence by learner email and ISO date.

`install.sh` accepts `--non-interactive` and `--no-login`. It must run as root
in the Buildroot guest. The environment accepts `USER_ID`, `CURRENT_DATE`,
`SYSTEM_PASSWORD`, and `LEVEL_PASSWORD_ROOT`. The seed is SHA-256 of exact
UTF-8 bytes `email + ISO date + exercise password + level password`, with no
separator or newline. A separate `...Case` password selects shared case IDs.

The payload contains no `checklevel`, expected-answer file, or correctness
decision. Stage 1 and 10 occupy display levels 1 and 10. The case hash sorts
stages 2-9 by `SHA256(CASE_HASH + ":order:" + stage_id)`, breaking ties by
stage ID. Each stage keeps its own level-password suffix and answer derivation
regardless of display slot. The installer records each slot's stage ID in a
root-owned `/etc/polylinux-operations/stages/levelN` file for dispatch only.
The installer trims and lowercases the entered email before deriving seeds,
matching the unified grader's email normalization.
The theme index is the first hexadecimal digit of
`SHA256(CASE_HASH + ":theme")`, interpreted as 0-15. Row 1 in `themes.psv`
is index 0. The external grader must reproduce this selection because themed
file contents affect state codes for the file and permission stages.
For the fixed vector `learner@example.edu`, `2026-12-03`,
`exercisePassword`, and `levelPassword`, the theme index is 0 and the
displayed stage order is `1,2,3,6,4,5,7,9,8,10`.
`operations-validate` hashes observed state for action stages 5, 6, 7, and 9
and prints a code for correct and incorrect states alike. For file and
permission stages it renders the current account's owner and group as
`learner`, so the code does not depend on the shuffled display level.
External grading
must reproduce the slot-to-stage mapping before comparing answers. `verify.sh`
and `test.sh` are source-only
development files, as is `test-seeds.sh`. Run `sh build-client-payload.sh`
after source changes. The `client-payload/` directory contains only the files
named by `client-payload-files.txt`; package it with Builder2 script 03 using
`--payload-subdir client-payload`. This works even with Builder2 copies that
do not interpret the allowlist themselves.

The client allowlist includes root `.profile` and `themes.psv`; the first-login hook starts
`install.sh` and a runtime ready marker avoids reinstalling on later root
logins. The installer puts the learner banner in `/etc/profile`. Generated
`README.txt` files are fully star-bordered at 80 columns.
The installer creates `/home` before calling BusyBox `adduser`; this is
required by the minimal Lab 12 Buildroot baseline.

Current status: revised source. Guest execution, process ownership, local HTTP
behavior, external expected answers, and exact packaged v86 boot need retesting.
