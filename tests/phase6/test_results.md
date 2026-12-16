# Expected vs actual - Phase VI

Evidence reviewed from the actual student screenshots in screenshots/phase_6/ and real TKPROF outputs in trace/.

| Test | Actual evidence |
|---|---|
| Install | 10 object rows visible in 01_triggers.png; status and enabled confirmation need clearer output. |
| Weekday/weekend/holiday coverage | 03_rule_tests.png reports ALL RULE AND AUDIT TESTS PASSED, including holiday denial and removal of disposable data. A separate weekday UPDATE denial is shown in 05_rule_test.png. |
| Audit after rollback | Actual 22 DENIED and 4 ALLOWED test audit entries survived rollback (03_rule_tests.png). Capture the detailed audit rows with usernames. |
| SQL injection | Normal lookup expected=1 actual=1; injection expected=0 actual=0; PASS (04_sql_injection.png). |
| Employee role | Weekday denial shown, but employee identity not established. Retake as GF_EMP_TEST. |
| Viewer role | 06_access_control.png shows CREDO_ADMIN, not GF_VIEW_TEST. Not valid proof; retake using the corrected connection guard. |
| SQL Trace / TKPROF | A and B actual files and measured comparison present; recursive summaries in 07a/07b. |

Capture clear object status, detailed audit rows, and correct employee and viewer sessions before submission.
