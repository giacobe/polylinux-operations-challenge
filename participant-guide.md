---
title: "Lab 12: Linux Operations Challenge"
short_title: "Operations Challenge"
panel_title: "Learning Path"
form_url: ""

---

# Linux Operations Challenge

You are the on-call IT operator for a fictional service organization. The
organization and its activity are chosen from sixteen settings using your email
and exercise date. Its production stations still show a previous list, although a
current list export reached the server. Investigate the import, restore the
needed files, preserve healthy workers, check the local feed, automate an
audit, and report the result.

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
The first and final stages stay in place; the eight middle tasks may appear
in a different order for another participant or exercise date.
Submit one exact
answer per level in the external exercise form. Preserve case, punctuation,
leading zeroes, and pipe separators. There is no VM-side answer checker.

For any stage that asks you to change VM state, make the requested change,
then run:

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

| Task | First hint | Next hint |
| --- | --- | --- |
| 1 | Browse the operations lead's inbox. | Find the production station problem for the current event; archived emails concern earlier work. |
| Delivery receipts | Read the delivery receipts. | Match event, export, production channel, and received status. |
| Import journal | Filter by the current event and export. | Join the missing station publication to its import transaction. |
| Archive review | List the compressed history first. | Find the file list approved for production, not a draft or preview. |
| File restoration | Read the approved file list. | Search staging and quarantine for its exact filenames. |
| Service access | Inspect directory and file modes and groups. | The feedagent account needs traversal before it can read the file. |
| Worker isolation | Compare worker roles with event records. | A preview worker still reads an old list. |
| Local feeds | Confirm the listeners with `ss`. | Query both local feeds and match the event and export. |
| Audit script | Read the audit specification. | Filter rows by the event named in each input directory. |
| 10 | Start with the operations lead's closeout request. | Correlate the import, affected batch, and service check files. |

## Troubleshooting

If a process or local listener is missing after a VM reset, rerun the
installer with the same email and date. A browser reset discards your VM
changes.
