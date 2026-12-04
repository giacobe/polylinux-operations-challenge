# Lab 12: Linux Operations Challenge

First test variation: concert admission at a fictional venue. Ten independent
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
development files, as is `test-seeds.sh`. `client-payload-files.txt` is an explicit packaging
allowlist so they are excluded from the VM.

Current status: source draft. Buildroot guest execution, process ownership,
local HTTP behavior, independent grader answers, and exact packaged v86 boot
remain to be validated.
