# First variation: concert admission

The numbers below are stable stage IDs for development. Display positions 2-9
are deterministically permuted by the case seed. Display positions 1 and 10
always use stages 1 and 10. The external grader must reproduce that mapping
before comparing each numbered form answer.

| Level | Primary skill | Evidence and action | Answer |
| --- | --- | --- | --- |
| 1 | Navigation | Find the ticket manager's scanner email among inbox and archive messages | `INC-` plus 8 lowercase hex characters |
| 2 | Search | Match event, export, channel, and delivery status across receipts | Relative `directory/filename.receipt` path |
| 3 | Text correlation | Join scanner status and import transaction to identify first failure | `TX-...|E-...` |
| 4 | Archive inspection | Recover the production-approved file list from tar/gzip history | `REV-` plus 6 lowercase hex characters |
| 5 | File movement | Move approved ticket-list files and preserve unrelated files | 16 lowercase hex state code |
| 6 | Permissions | Restore real scannerfeed group access without changing other state | 16 lowercase hex state code |
| 7 | Processes | Terminate obsolete rehearsal worker; preserve entrance workers | 16 lowercase hex state code |
| 8 | Networking | Inspect local listeners and query both admission feeds | `port|HTTP-status|code` |
| 9 | Scripting | Audit seeded ticket lists for the named event, including missing input | 16 lowercase hex behavior code |
| 10 | Reporting | Correlate import, batch-impact, and restoration records | `CAUSE-...|integer|REST-...` |

All levels have independent evidence and can be visited in any order. Discovery stages are 1-4,
8, and 10. Action stages are 5–7 and 9. State capture includes protected
objects or workers and gives no local correctness judgment.

The case-wide event, act, doors time, and ticket-list export repeat consistently
across the evidence. The Level 4 approved file list and Level 5 repair use the
same case-scoped filenames. Distractors fail at least one explicit selector.
