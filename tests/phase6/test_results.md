# Expected vs. actual

Status: one actual weekday denial supplied; other evidence has not been captured in this repository.

| Test | Expected | Actual |
|---|---|---|
| Install | 10 VALID objects, 6 enabled triggers | Pending |
| Weekday INSERT, UPDATE, DELETE | 21 denials with ORA-20101 | One weekday UPDATE denial observed; all other cases need full evidence |
| Non-holiday weekend | INSERT allowed, two-row UPDATE counted once | Pending |
| Weekend holiday | INSERT denied and row absent | Pending |
| Audit after rollback | 22 DENIED and 4 ALLOWED; user name recorded | Pending |
| SQL injection | Normal lookup correct; injection input 0 | Pending |
| Employee role | Read permitted; no test-date or holiday DML privilege | Weekday rejection supplied; session identity and remaining privilege evidence not supplied |
| Viewer role | Read allowed; UPDATE and audit access blocked | Pending |
| SQL Trace / TKPROF | Two formatted outputs and actual comparison | Pending |

Copy the actual results to actual_results.txt, record pass/fail based on real execution, and include screenshots. Do not mark a failed or unexecuted test as passed.
