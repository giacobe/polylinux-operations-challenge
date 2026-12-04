# First variation: concert admission

| Level | Primary skill | Evidence and action | Answer |
| --- | --- | --- | --- |
| 1 | Navigation | Find current incident brief among archived notices | `INC-` plus 8 lowercase hex characters |
| 2 | Search | Find current received bundle among stale copies | Relative `directory/filename.bundle` path |
| 3 | Text correlation | Match event, transaction, and first causal failure | `TX-...|E-...` |
| 4 | Archive inspection | Recover approved manifest from tar/gzip archive | `REV-` plus 6 lowercase hex characters |
| 5 | File movement | Move manifest-listed files, preserve unrelated files | 16 lowercase hex state code |
| 6 | Permissions | Repair only intake directory mode | 16 lowercase hex state code |
| 7 | Processes | Terminate obsolete preview, preserve two workers | 16 lowercase hex state code |
| 8 | Networking | Inspect local listeners and query production HTTP feed | `port|HTTP-status|event-code` |
| 9 | Scripting | Implement executable audit over fresh input | 16 lowercase hex behavior code |
| 10 | Reporting | Correlate self-contained incident dossier | `CAUSE-...|integer|REST-...` |

All levels have independent evidence and can be visited in any order. The
displayed order follows the incident chronology. Discovery stages are 1–4,
8, and 10. Action stages are 5–7 and 9. State capture includes protected
objects or workers and gives no local correctness judgment.
