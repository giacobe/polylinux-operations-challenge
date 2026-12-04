---
title: "Lab 12: Linux Operations Challenge"
short_title: "Operations Challenge"
panel_title: "Learning Path"
form_url: ""

---

# Linux Operations Challenge

The ticket scanners at a fictional concert venue still have yesterday's
admission list. You are the on-call Linux operator. Investigate the failed
import, restore the correct files, preserve healthy workers, check the local
scanner feed, automate an audit, and report the result.

Sign in as root in the PolyLinux browser VM. The installer asks for your email
and creates ten level accounts. Read `README.txt` in each level home for the
exact task and answer format. Start with:

```sh
pwd
cat README.txt
ls
```

Use `nextlevel` and `prevlevel` to navigate. Levels tell one story but each
has its own evidence, so you may revisit or skip a level. Submit one exact
answer per level in the external exercise form. Preserve case, punctuation,
leading zeroes, and pipe separators. There is no VM-side answer checker.

For levels 5, 6, 7, and 9, change the requested VM state, then run:

```sh
operations-validate
```

It prints a 16-character code for the state it sees. It does not tell you
whether your work is correct. Unrequested changes in the controlled work area
can change the code.

## Command reference

`find` searches files; `grep` filters records; `tar -tzf` lists an archive;
`tar -xzf` extracts one; `mv` moves files; `chmod` changes modes; `ps` and
`kill` inspect and signal processes; `ss -ltn` lists TCP listeners; `curl`
requests the local HTTP feed. Use `awk` and shell loops for the audit script.

## Progressive hints

| Level | First hint | Next hint |
| --- | --- | --- |
| 1 | Look in the inbox. | The current notice is separate from the archive. |
| 2 | Search every bundle branch. | Match both event and received status. |
| 3 | Filter by tonight's event. | Correlate the transaction across records. |
| 4 | List the archive first. | Choose approved status for tonight's event. |
| 5 | Read the manifest. | Search staging and quarantine for each listed name. |
| 6 | Inspect the intake mode. | Preserve the file and control directory. |
| 7 | Compare role labels. | The preview role belongs to an old event. |
| 8 | Inspect the service map. | Query the production port on loopback. |
| 9 | Read the audit specification. | Count statuses from the argument directory. |
| 10 | Use the event ID. | Combine cause, count, and restoration marker. |

## Troubleshooting

If a process or local listener is missing after a VM reset, rerun the
installer with the same email and date. A browser reset discards your VM
changes.
