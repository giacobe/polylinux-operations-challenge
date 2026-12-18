# Lab 12 toolset

The proposed `lab12-operations-v1` baseline starts from `basic-unified-nano`
and adds iproute2 `ss`, curl, and BusyBox `httpd`. Learners use shell navigation,
`find`, `grep`, `awk`, `tar`, `mv`, `chmod`, `ps`, `kill`, `ss`, `curl`, and POSIX
shell scripting. The access stage uses a real `feedagent` account and group; the
installer requires `adduser` and `chgrp`. The installer additionally requires the commands listed in
its preflight loop. `operations-validate` uses `stat`, `readlink`, `sha256sum`,
`sort`, and `/proc`.

Level 8 uses two HTTP listeners bound to `127.0.0.1`. It requires no external
network, DNS, DHCP, or network namespace. The exact guest must prove that
BusyBox `httpd` accepts a loopback address and seeded port, `ss` displays
both listeners, and curl retrieves the intended response.
