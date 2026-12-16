# GarageFlow desktop app

Bizimana Credo | 20252SEN031 | Group I

## What it does

A Windows desktop form lets an employee view the latest 50 fault events, filter by vehicle ID, view its total recorded faults and request a severity update. It reads the actual PDB through SQL*Plus and calls the Phase V function and procedure; there is no sample database, mock data or separate copy.

**Innovation option:** User interface. The Phase 0 plan named Oracle APEX. The implementation uses Windows PowerShell 5.1 (WinForms) and Oracle SQL*Plus 21c instead, because the project already runs on Windows with SQL*Plus and no additional Python installation or APEX/ORDS setup is needed. Confirm your installed versions with `powershell -NoProfile -Command "$PSVersionTable.PSVersion"` and `sqlplus -v` in CMD.

## Install and open

1. Finish Phases IV–VI first. Connect to the GarageFlow PDB as CREDO_ADMIN in SQL Developer; open `01_grant_app_access.sql` and press F5. Existing GF_EMP_TEST / GF_EMPLOYEE_ROLE from Phase VI must exist. Do not rerun CREATE ROLE if it already exists.
2. Keep `GarageFlow.ps1` and `START_GARAGEFLOW.bat` in the same folder. On the Windows Oracle PC, verify `where sqlplus` in Command Prompt. Double-click `START_GARAGEFLOW.bat` (or run it from CMD). The process-only execution-policy option does not change system policy.
3. Use your existing local GF_EMP_TEST password and Oracle connection host/port (normally localhost, 1521). The app uses the fixed project service I_20252SEN031_CREDO_GF_DB; enter the correct host and port if different. The password field is masked. Do not screenshot or share your password. If an existing password uses characters unsupported by this launcher, ask your DB administrator to set a strong compatible password locally; never include it in source code.
4. Click **View fault history**. Copy a displayed event ID into Event ID, select severity 1–5 and click **Update severity**. Leave "Save permanently" unchecked for the defence. On a normal weekday or holiday Oracle should deny the update; on an ordinary weekend the procedure is allowed and the demonstration rolls back. Permanent changes require explicit confirmation.
5. In SQL Developer as owner, run `queries/phase6/01_audit_log.sql` and find the employee's attempt. On a denied date the procedure may wrap ORA-20101 in ORA-20029; the message contains the original denial. Do not alter the system clock or grant the application the test-date package.

## Security

The app is a client of the existing employee account, not an owner/SYS account. Phase VI grants limit the employee. The two additional EXECUTE grants expose the existing function and procedure only. SQL statements use fixed query templates and bind variables, with strict character/length validation before assigning input to those binds. Each session validates its user and PDB. Changes pass through PR_UPDATE_FAULT_SEVERITY and the existing FAULT_EVENT trigger. Credentials are kept in memory during the running app and sent to SQL*Plus via redirected standard input, never written to a config file or passed in process arguments. Use this on the local educational Oracle PC, not a public network without secured Oracle transport.

## Evidence

- [Live fault history](screenshots/01_live_fault_history.png) — actual fault records retrieved from the GarageFlow PDB as GF_EMP_TEST.
- [Denied update](screenshots/02_denied_update.png) — Oracle rejects a severity update to EVT_000000 on a weekday; ORA-20029 wraps ORA-20101.
- The matching GF_AUDIT_LOG row still needs to be captured as `screenshots/03_app_audit.png` using the [Phase VII evidence checklist](../screenshots/phase7/README.md).

The two application EXECUTE grants, live fault retrieval and weekday denial have been demonstrated. Review the actual owner audit record before the defence.

## Optional upgraded interface

A [CRUD dashboard](dashboard/README.md) is included as a separate extension using the same Oracle PDB and restricted employee role. It adds live KPI cards, searchable records and vehicle/fault-event creation, editing and deletion. Use the dashboard's grant script and launcher for local testing. Existing screenshots demonstrate the original interface; validate the new dashboard on the Oracle PC before presenting it as tested.
