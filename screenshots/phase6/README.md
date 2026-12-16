# Phase VI - Evidence checklist

Capture the actual database output. Include SHOW CON_NAME or the visible GarageFlow PDB and account where possible. Run [00_capture_owner_tests.sql](../../tests/phase6/00_capture_owner_tests.sql) once as CREDO_ADMIN to collect evidence for screenshots 01–05.

1. 01_triggers.png - plsql/triggers/09_verify_objects.sql: 10 VALID objects and six enabled triggers.
2. 02_holidays.png - queries/phase6/02_holidays.sql: the upcoming public holidays.
3. 03_rule_tests.png - tests/phase6/01_rule_and_audit_tests.sql: weekday INSERT/UPDATE/DELETE rejected, ordinary weekend permitted, public holiday rejected, rollback and retained audit. Add 03a/03b screenshots if needed so all results are readable.
4. 04_audit_log.png - queries/phase6/01_audit_log.sql: usernames, operation, ALLOWED/DENIED and timestamps.
5. 05_sql_injection.png - tests/phase6/02_injection_test.sql: normal lookup and hostile-looking text returning zero.
6. 06_access_control.png - security/phase6/04_employee_test.sql and 05_viewer_test.sql: employee restriction and missing viewer privilege. Use 06a/06b separately if needed; native audit can be added too.
7. 07_performance.png - both actual TKPROF summary tables; use 07a/07b for separate files. Include their matching trace worksheet PDB evidence if possible.

Save actual screenshots only, never credentials. The project owner must capture these on the Oracle installation; include the relevant screenshots in the final PDF report. Extra screenshots are welcome.
