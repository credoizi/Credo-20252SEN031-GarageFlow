# GarageFlow - CRUD dashboard

**Bizimana Credo | 20252SEN031 | Group I**

The upgraded Windows desktop interface connects to the existing Oracle PDB as the restricted employee account, GF_EMP_TEST. It does not recreate tables, change keys, disable triggers or require Python, Node.js or Oracle APEX.

## Installation (on your Oracle PC)

1. In SQL Developer, open your existing CREDO_ADMIN connection to **I_20252SEN031_CREDO_GF_DB**.
2. Open `02_grant_dashboard_access.sql` and run it with **F5**. It grants the employee role EXECUTE on four already-existing routines. Existing Phase VI users, DML grants, procedures and triggers must already be installed. Do not rerun the database creation or role-creation scripts.
3. Keep the following files in the same folder: `GarageFlow_Dashboard.ps1`, `START_DASHBOARD.bat`. Double-click **START_DASHBOARD.bat**. In CMD, `where sqlplus` should show your Oracle SQL*Plus executable. Requires Windows PowerShell 5.1, .NET Framework WinForms and SQL*Plus 21c (CSV output support).
4. Enter the existing GF_EMP_TEST password locally, leave localhost/1521 if those are your normal connection details, then click **Connect**. The app validates the Oracle session user and PDB before accessing records.
5. Keep **Save permanently** unchecked for demonstrations.

If your password includes characters unsupported by the launcher, ask the database administrator to set a compatible strong password locally. Do not share or store it in Git.

## What the interface does

- **Overview:** real counts of vehicles, fault events, high-severity faults and vehicle models; latest 20 records.
- **Vehicles:** search exact vehicle ID or list the first 100. Select a table row to populate the form. Register a new vehicle, modify model/owner/route, or delete one vehicle by its exact ID. Existing vehicle model IDs are read from Oracle. A vehicle referenced by existing fault events cannot be deleted because its foreign key protects the history.
- **Fault events:** search exact vehicle ID or event ID and view up to 100 matching events. Filter by a vehicle to call FN_VEHICLE_FAULT_COUNT for the total. Select a row to populate the form. Record a new fault using an existing vehicle and fault type, date, mileage, severity and difficulty; generate an event ID if desired. Update the severity or delete one fault event by ID. Optional sensor readings are left NULL on new entries.
- **Oracle activity:** shows the actual session user/PDB and success, rollback, commit or error messages returned by SQL*Plus. This on-screen activity is **not the database audit log**. The authoritative audit entries remain in the owner-only GF_AUDIT_LOG.

## How it protects the database

- PR_REGISTER_VEHICLE, PR_RECORD_FAULT and PR_UPDATE_FAULT_SEVERITY use Phase V business logic.
- Vehicle updates and single-record DELETE statements use bind variables, exact primary keys and existing Phase VI DML permissions. No new DELETE CASCADE rules are introduced. An affected-row check detects missing IDs.
- SQL*Plus receives the masked employee password through redirected stdin only, not in process arguments or files. IDs, text and numeric inputs are validated before binding. User-entered English text is single-line and apostrophes are safely escaped. No arbitrary SQL, system administration or user-account creation is exposed.
- The existing weekday/holiday triggers remain enabled. Every write attempt is evaluated by Oracle, not by the app. On weekdays/holidays, an update, insert or delete can return ORA-20101 or an error wrapping it. Owner-only date simulation is not exposed.
- Rehearsal mode rolls back every successful write, while database audit attempts may remain recorded. In permanent mode, each mutation requires confirmation. Confirm the exact record ID and only commit truly intended changes.
- If an operation times out in permanent mode, check the record before retrying.
- The app is intended for a local classroom Oracle installation. Do not use this SQL*Plus transport over an untrusted network.

## Quick demonstration test

The upgraded dashboard has been connected to the live GarageFlow PDB on Credo's Oracle PC. The overview displays 936 vehicles, 29,431 fault events, 4,992 high-severity events and 19 vehicle models. A vehicle deletion was denied by the weekday trigger and recorded in the audit log.

| Test | What to verify |
|---|---|
| Connect | Live PDB name and GF_EMP_TEST in Oracle activity; actual KPI counts populate. |
| Search | Find a known vehicle and an actual event ID; choose a live row. |
| Register vehicle | Use an unused demo vehicle ID (e.g. GFDEMO_001), choose a real model and fill owner/route. On a weekday the trigger denies; on a non-holiday weekend rehearsal mode rolls back. |
| Record fault | Use Generate event ID and an existing vehicle/fault type. Choose date, mileage, severity and difficulty. Rehearsal must not leave a new row. |
| Update severity | Select a real event, choose 1-5, keep Save permanently unchecked. Oracle denies on blocked dates; on allowed dates it rolls back. |
| Delete event or vehicle | Use rehearsal mode. Oracle denies on prohibited dates; FK also prevents a vehicle deletion while it has fault history. Verify unchanged data. |
| Audit | As CREDO_ADMIN, query GF_AUDIT_LOG and show the employee's actual attempts. |

For the defence, show live records, demonstrate an attempted write, and show how PL/SQL and the audit table enforce security. A denial is expected on a prohibited day. Do not switch the database clock or grant the date-test package to the app. Use the following evidence when preparing for the live demonstration.

## Demonstration evidence

- [Live dashboard](../screenshots/phase_7/01_live_dashboard.png)
- [Procedure, function and rollback test](../screenshots/phase_7/02_procedure_function.png)
- [Denied operations](../screenshots/phase_7/03_denied_and_audit.png)
- [Employee audit log](screenshots/03_app_audit.png)
- [Privilege test](../screenshots/phase_7/04_privileges.png)
