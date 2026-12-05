---
title: "Lab 12: Linux Operations Challenge"
short_title: "Operations Challenge"
panel_title: "Learning Path"
form_url: ""

---

# Linux Operations Challenge

You are the on-call IT operator for Harbor Hall, a fictional concert venue.
The ticket manager reports that the entrance scanners still show yesterday's
list. Tonight's ticket list reached the admission server, but the scanners
have not loaded it. Investigate the import, restore the needed files,
preserve healthy workers, check the local scanner feed, automate an audit,
and report the result.

Sign in as root in the PolyLinux browser VM. The installer asks for your email
and creates ten level accounts. Read `README.txt` in each level home for the
exact task and answer format. Start with:

```sh
pwd
cat README.txt
ls
```

Use `nextlevel` and `prevlevel` to navigate. Each stage has its own working
area and evidence, so you may revisit or skip it without an earlier answer.
Submit one exact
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
| 1 | Browse the ticket manager's inbox. | Find the scanner problem for tonight's event; archived emails concern earlier work. |
| 2 | Read the delivery receipts. | Match event, export, production channel, and received status. |
| 3 | Filter by tonight's event and export. | Join the missing scanner publication to its import transaction. |
| 4 | List the compressed history first. | Find the file list approved for production, not a draft or preview. |
| 5 | Read the approved file list. | Search staging and quarantine for its exact filenames. |
| 6 | Inspect directory and file modes and groups. | The scannerfeed account needs traversal before it can read the file. |
| 7 | Compare worker roles with event records. | A rehearsal worker still reads an old ticket list. |
| 8 | Confirm the listeners with `ss`. | Query both local feeds and match the event and export. |
| 9 | Read the audit specification. | Filter rows by the event named in each input directory. |
| 10 | Start with the manager's closeout request. | Correlate the import, affected batch, and scanner check files. |

## Troubleshooting

If a process or local listener is missing after a VM reset, rerun the
installer with the same email and date. A browser reset discards your VM
changes.
