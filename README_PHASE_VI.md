# GarageFlow - Phase VI: Advanced Programming and Auditing

Name: Bizimana Credo
Student ID: 20252SEN031
Group: I
PDB: I_20252SEN031_CREDO_GF_DB
Schema: CREDO_ADMIN

## What is included

The six original Phase IV tables are protected. Phase VI adds HOLIDAYS and GF_AUDIT_LOG, five simple statement triggers and one compound trigger, a date rule function, an injection-safe lookup, a security and audit package, security roles, trace scripts, testing scripts, an implementation report and a screenshot checklist.

Calendar restrictions apply to all six tables, including operations from existing Phase V procedures. Finish earlier data-loading and tests first. No original tables are dropped or recreated. The schema owner can simulate dates only in an individual test session; all simulated audit entries are marked Y.

## Run order

1. In SQL Developer, connect as CREDO_ADMIN to the GarageFlow PDB. Finish any pending work. Open the saved plsql/triggers/00_install_phase6.sql and press F5. If relative @@ paths do not work, run 00_install_all_in_one.sql instead, or execute 00_preflight.sql and individual scripts 01 through 09 in order. Verify 10 VALID PL/SQL objects and six ENABLED triggers.
2. Run [tests/phase6/00_capture_owner_tests.sql](tests/phase6/00_capture_owner_tests.sql) in a fresh CREDO_ADMIN worksheet with F5 to capture compilation, holiday, weekday/weekend/holiday, rollback, audit and injection evidence in one run. Save the actual Script Output (or phase6_owner_evidence.txt spool file). Individual scripts remain available if relative @@ paths fail. Update tests/phase6/test_results.md from the actual results.
3. On the Windows Oracle host, open SQL*Plus as SYSDBA from CDB$ROOT (sqlplus / as sysdba). Execute security/phase6/01_sys_create_roles_users.sql using @ followed by the actual full saved path, in double quotes if necessary. Choose distinct strong passwords locally. Run this only once. If both users and roles already exist, run security/phase6/01b_sys_verify_and_grant.sql as SYSDBA instead; it repairs grants without recreating accounts or changing passwords.
4. Back in CREDO_ADMIN, run security/phase6/02_owner_grant_privileges.sql. As SYSDBA from root, run security/phase6/03_sys_native_audit.sql once. The latter enables complementary auditing for failed DML.
5. Create two SQL Developer connections GF_EMP_TEST and GF_VIEW_TEST, using the same host, port and PDB service as the owner. Run security/phase6/04_employee_test.sql and 05_viewer_test.sql respectively. Expected permission errors are intentional. As SYSDBA from root, run queries/phase6/03_native_audit_sys.sql. As owner run the custom audit query again.
6. Use trace/00_trace_and_format.sql in a fresh CREDO_ADMIN SQL*Plus session on the Oracle host to run and format both traces without Python, or run the two trace scripts in separate SQL Developer sessions and format them manually. The commands are in the trace scripts. Both actual TKPROF text files and the measured [comparison](trace/comparison.md) are included; repeat the scripts only if new measurements are needed.
7. Save real screenshots in [screenshots/phase_6/](screenshots/phase_6/). The [Phase VI report](docs/phase6_report.pdf) includes the actual TKPROF figures and screenshots. Follow the [final evidence checklist](screenshots/phase7/README.md) for the remaining viewer, audit and live-demo evidence.
8. Merge the folders into your existing GitHub repository. Do not delete previously submitted phases. Commit after verifying the tests and report.

## Expected results and evidence status

One actual weekday UPDATE rejection (ORA-20101) has been supplied by the student; see tests/phase6/actual_results.txt. Both actual TKPROF reports are now included: A updated one row, and B recorded two 50-row executions. The measured comparison is in trace/comparison.md. The uploaded rule/audit and SQL injection screenshots confirm their test summaries; see the [actual evidence review](tests/phase6/actual_results.txt). The Phase VII application also demonstrates an actual denial as GF_EMP_TEST. The viewer privilege and matching application audit evidence remain outstanding. The following list distinguishes expected test behavior from the separately recorded test results.

- 21 WEEKDAY denials (18 coverage statements and three actual vehicle operations).
- Four ALLOWED attempts on a non-holiday Saturday (one vehicle, two fault events, one two-row UPDATE).
- One public-holiday Saturday INSERT denied.
- 22 DENIED and four ALLOWED test audit records survive rollback, with no disposable business rows remaining.
- SQL injection-like input returns zero; normal lookup returns the actual count.
- Employee and viewer privileges are limited. Viewer UPDATE fails independently of the weekday rule.
- TKPROF output and comparison: captured on the student's Oracle installation; see trace/transaction_A.txt, trace/transaction_B.txt and trace/comparison.md.

## Maintenance and safety

The owner must maintain the official calendar monthly. At preparation time, January 2027 is upcoming; December 2026 dates are also seeded. Do not delete historical holidays. The audit table has one attempt per DML statement (not per affected row). ALLOWED is a calendar decision, not proof of commit or constraint success. The application log records statements that reach triggers; native Oracle auditing is complementary for failed statements rejected earlier. Owner and SYS are trusted administrators. No employee or viewer grants on HOLIDAYS, GF_AUDIT_LOG or PKG_GF_GUARD. After a test, clear the test date with EXEC pkg_gf_guard.clear_test_date; or close the worksheet session.
