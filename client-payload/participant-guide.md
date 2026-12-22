---
title: "Lab 12: Linux Operations Challenge"
short_title: "Operations Challenge"
panel_title: "Learning Path"
form_url: ""

---

# Linux Operations Challenge

You are the on-call IT operator for a fictional service organization. A
production station is using an earlier list even though a current export
reached the server. Investigate the evidence, make the requested repairs,
check the local service, and prepare a closeout.

Your email and exercise date select one of sixteen settings. The same inputs
also determine the order of the eight middle tasks. The opening task and
closeout stay in place. Every task has its own evidence and can be solved
without an answer from another task.

## Start and navigate

Log in to the browser VM as `root`. The lab asks you to enter and confirm your
email address, then opens the first level. At each level, begin with:

```sh
pwd
cat README.txt
ls -la
```

`README.txt` states the current assignment, the evidence to use, and the
exact answer format. Use `nextlevel` and `prevlevel` to move between levels;
you may return to a task later. Submit answers in the form by the **displayed
level number**, regardless of which task appears there.

## Resources you may encounter

| Resource | What it may contain |
| --- | --- |
| `README.txt` | The assignment and required answer format for the current level |
| `data/` | Emails, receipts, event records, journals, file lists, audit specifications, or service information |
| `work/` | Files or scripts you may need to repair, move, or create when instructed |
| `.eml` | An email's sender, recipient, subject, time, and message |
| `.psv` and `.csv` | Records separated by pipes or commas; read the header to identify columns |
| `.tar.gz` | An archive of files that you can list and inspect |
| Local TCP listeners | Service responses available through `127.0.0.1` inside the VM |

The names and contents depend on your selected setting. Use the identifiers
in your own `README.txt` to distinguish current production evidence from
older, preview, held, or unrelated records.

## Command toolbox

The examples below show command patterns. Replace uppercase placeholders
such as `FILE`, `DIRECTORY`, `PORT`, and `PID` with values from your level.

| Purpose | Command pattern |
| --- | --- |
| Show your location or files | `pwd`; `ls -la`; `find data -type f` |
| Read a file | `cat FILE` |
| Search files by name | `find DIRECTORY -type f -name 'PATTERN'` |
| Search text in a file or tree | `grep -n 'TEXT' FILE`; `grep -r 'TEXT' DIRECTORY` |
| Select fields in pipe-separated records | `awk -F '|' '{print $1, $3}' FILE` |
| Select fields in comma-separated records | `awk -F, '{print $1, $2}' FILE` |
| List or read an archive | `tar -tzf ARCHIVE`; `tar -xOzf ARCHIVE MEMBER` |
| Inspect ownership and modes | `ls -ld DIRECTORY`; `ls -l FILE`; `stat FILE` |
| Move a file or change access | `mv SOURCE DESTINATION`; `chmod MODE DIRECTORY` |
| Inspect or stop a process | `ps`; `kill PID` |
| Inspect or query a local service | `ss -ltn`; `curl -i http://127.0.0.1:PORT/` |
| Make and run a shell script | `chmod +x work/SCRIPT`; `./work/SCRIPT DIRECTORY` |

Read a command's output before deciding what to change. In particular,
compare every field that the assignment names; matching one identifier may
still leave several plausible records.

## Changes and validation codes

Some tasks ask you to change files, permissions, processes, or a script.
Perform the requested change within that level, then run:

```sh
operations-validate
```

It prints a 16-character lowercase hexadecimal code for the state it sees.
The command does not say whether the state is correct. Extra changes to the
controlled work area can change the code, so preserve unrelated files and
running services as directed by `README.txt`.

Other tasks ask you to discover a value or derive a short answer from the
evidence. Use the format in that level's `README.txt`. Preserve case,
hyphens, leading zeroes, relative-path spelling, and pipe separators. Submit
only the answer, without a label or explanation. If you display an answer
containing `|` in the shell, quote the whole string so the pipe is treated as
text:

```sh
printf '%s\n' 'FIELD1|FIELD2'
```

There is no correctness checker inside the VM. The external form grades
your submissions.

## If you reset the VM

A browser VM reset discards changes you made to files and processes. Sign in
again using the same email. A run on the same exercise date recreates the
same theme, task order, and evidence. Read the new `README.txt` before
continuing if the date has changed.
