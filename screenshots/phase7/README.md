# Phase VII - final screenshots

Bizimana Credo | 20252SEN031 | Group I

Use the existing GarageFlow database. Do not recreate the PDB or rerun installation scripts. Run SQL scripts in SQL Developer with **F5 (Run Script)**. Keep passwords out of screenshots.

## 1. Application audit

Connect as **CREDO_ADMIN** to service `I_20252SEN031_CREDO_GF_DB`. Run this read-only query after the application severity-update denial:

```sql
SHOW USER
SHOW CON_NAME
SELECT audit_id, attempt_user,
       TO_CHAR(attempt_time,'YYYY-MM-DD HH24:MI:SS') AS attempt_time,
       table_name, operation, result, reason, test_mode
FROM gf_audit_log
WHERE attempt_user = 'GF_EMP_TEST'
  AND table_name = 'FAULT_EVENT'
  AND operation = 'UPDATE'
  AND result = 'DENIED'
  AND test_mode = 'N'
ORDER BY audit_id DESC FETCH FIRST 5 ROWS ONLY;
```

Capture the PDB name and the actual audit row showing GF_EMP_TEST, date/time, FAULT_EVENT, UPDATE and DENIED. Use the matching attempt time. If no row is returned, investigate the original denial with [the full audit query](../../queries/phase6/01_audit_log.sql); do not invent an entry.

Save as `innovation/screenshots/03_app_audit.png`.

## 2. Viewer permission test

Create or open a SQL Developer connection using username **GF_VIEW_TEST**, its existing local password, host localhost, port 1521 and service name `I_20252SEN031_CREDO_GF_DB`. Run [05_viewer_test.sql](../../security/phase6/05_viewer_test.sql) with F5. The session must show GF_VIEW_TEST, not CREDO_ADMIN. Expected: the viewer can count vehicles, but the UPDATE is rejected with ORA-01031; the audit table is not accessible.

Save as `screenshots/phase7/04_privileges.png`.

## 3. Live procedure, function and audit demonstration

Open a fresh CREDO_ADMIN worksheet connected to the GarageFlow PDB. Run [01_live_demo.sql](../../tests/phase7/01_live_demo.sql) with F5. This owner-only rehearsal uses controlled test dates, calls the function and procedure against actual records, rolls back the temporary severity change, verifies the original severity and shows the resulting audit entries. The audit records are marked as simulated test dates. Do not change the actual system clock.

Capture the output with the PDB, function count, procedure result, expected denied update, rollback verification and audit entries. Use two images if the output is too long.

Save as `screenshots/phase7/02_procedure_function.png` (and `03_denied_and_audit.png` if needed).

## Existing evidence

- [Live fault history and PDB](../../innovation/screenshots/01_live_fault_history.png).
- [Application denial](../../innovation/screenshots/02_denied_update.png).
- [Rule tests](../phase_6/03_rule_tests.png).
- [SQL injection test](../phase_6/04_sql_injection.png).
- [Phase III PDB evidence](../01_pdb_created.png).

During defence, show the real application, the source code and the data pipeline. No invented or simulated screenshots.
