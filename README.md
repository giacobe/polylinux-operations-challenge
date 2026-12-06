# Lab 12: Linux Operations Challenge

First test variation: concert admission at a fictional venue. The participant
is the on-call IT operator examining the venue admission server. Ten independent
level accounts represent stages of one incident. The exercise varies IDs,
filenames, ports, and answer evidence by learner email and ISO date. The
sixteen-setting story pool is planned in
`../docs/lab12-operations-challenge-design.md`; this payload implements only
the concert setting so far.

`install.sh` accepts `--non-interactive` and `--no-login`. It must run as root
in the Buildroot guest. The environment accepts `USER_ID`, `CURRENT_DATE`,
`SYSTEM_PASSWORD`, and `LEVEL_PASSWORD_ROOT`. The seed is SHA-256 of exact
UTF-8 bytes `email + ISO date + exercise password + level password`, with no
separator or newline. A separate `...Case` password selects shared case IDs.

The payload contains no `checklevel`, expected-answer file, or correctness
decision. `operations-validate` hashes observed state for levels 5, 6, 7,
and 9 and prints a code for correct and incorrect states alike. External
grading owns the expected answers. `verify.sh` and `test.sh` are source-only
development files, as is `test-seeds.sh`. Run `sh build-client-payload.sh`
after source changes. The `client-payload/` directory contains only the files
named by `client-payload-files.txt`; package it with Builder2 script 03 using
`--payload-subdir client-payload`. This works even with Builder2 copies that
do not interpret the allowlist themselves.

The client allowlist includes root `.profile`; its first-login hook starts
`install.sh` and a runtime ready marker avoids reinstalling on later root
logins. The installer puts the learner banner in `/etc/profile`. Generated
`README.txt` files are fully star-bordered at 80 columns.
The installer creates `/home` before calling BusyBox `adduser`; this is
required by the minimal Lab 12 Buildroot baseline.

Current status: revised source. Guest execution, process ownership, local HTTP
behavior, external expected answers, and exact packaged v86 boot need retesting.
