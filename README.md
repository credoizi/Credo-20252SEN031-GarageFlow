# GarageFlow - Vehicle Repair Management System

**Student:** Bizimana Credo  
**Student ID:** 20252SEN031  
**Group:** I  
**Course:** INSY 8311 - Database Development with PL/SQL  
**Instructor:** Eric Maniraguha  
**PDB:** I_20252SEN031_CREDO_GF_DB  
**Schema:** CREDO_ADMIN  
**Database:** Oracle Database 21c, SQL Developer and SQL*Plus  
**Repository:** https://github.com/credoizi/Credo-20252SEN031-GarageFlow

## 1. Problem and objectives

Small vehicle repair garages often store fault and repair details on paper or in separate spreadsheets. Staff may struggle to retrieve a vehicle's repair history, identify recurring faults and know which tools are needed. Inconsistent data also makes reporting and tracking changes difficult.

GarageFlow uses a normalized Oracle database to organize vehicle models, vehicles, fault types, fault events and required tools. Its main objective is to manage fault records and support vehicle diagnosis with reliable data.

Specific objectives:

- Organize the real dataset into six related tables in third normal form.
- Register vehicles, record faults, correct severity and retrieve fault history through PL/SQL.
- Analyze frequent faults, trends and severity changes using SQL window functions.
- Enforce a weekday/holiday rule, audit attempts and restrict access through database roles.
- Provide a live user interface that calls the existing Oracle code.

The Phase 0–I plan described a wider garage workflow including billing and repairs. The final implementation focuses on vehicle faults and diagnosis because the real dataset contains those records. Customer, invoice, payment and mechanic tables are future work, not implemented features.

## 2. Data source

The Chinese Vehicle Fleet Fault Association Dataset (Zheng, 2026), published on Mendeley Data, provides recorded vehicle and fault data.

| Raw file | Records | Columns |
|---|---:|---:|
| data/raw/fault_events.csv | 29,431 | 33 |
| data/raw/vehicle_fleet.csv | 936 | 20 |

Source: https://doi.org/10.17632/r98g7g6k5t.1  
Licence: CC BY 4.0.

Read the [dataset card](data/dataset_card.md), [research log](docs/research/research_log.md), and [proposal](docs/proposal/GarageFlow_Proposal.pdf). The original CSVs are preserved. The English working CSV used in Phase IV is kept locally rather than in this repository. To reproduce the load, obtain that translated file and place it at `data/processed/fault_events_english.csv`. The counts above refer to source files, not verified live table counts.

## 3. Business process (Phase I)

Modeling tool: diagrams.net (draw.io). The process begins when a customer brings a vehicle. Reception records the request, the mechanic inspects it and decides if a repair is needed. In the planned wider workflow, the cashier bills completed work and the vehicle is returned. The implemented database focuses on the diagnosis/fault information part.

- [Published diagram link](https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&highlight=0000ff&edit=_blank&layers=1&nav=1&title=Diagram.drawio&dark=auto#Uhttps%3A%2F%2Fdrive.google.com%2Fuc%3Fid%3D15bb2mImc2i9OmOBuT4_zYs5YPjo2smMc%26export%3Ddownload) (supplied by student; verify public access and that it opens the business process).
- [Business process PDF](docs/business_process/business_process_diagram.pdf)
- [Phase I explanation](docs/business_process/business_process_explanation.pdf)

## 4. Database design

![GarageFlow ERD](docs/design/erd.png)

The implemented core has VEHICLE_MODEL, VEHICLE, FAULT_TYPE, FAULT_EVENT, TOOL and FAULT_TYPE_TOOL. STG_FAULT_EVENTS supports loading, and HOLIDAYS and GF_AUDIT_LOG support the Phase VI security rules.

- [Normalization](docs/design/normalization.md)
- [Data dictionary](docs/design/data_dictionary.md)
- [Editable ERD](docs/design/erd.drawio)

## 5. How to run

The commands below are for a **new installation**, using Oracle 21c on Windows. Do not recreate your working PDB, reimport data or rerun one-time DDL on an already-installed database. Run all saved SQL scripts in SQL Developer with F5 unless otherwise specified. A local copy of the complete repository is required for relative script paths. Check each result before proceeding.

### Phase III - database setup

1. Start SQL*Plus with `sqlplus / as sysdba` and confirm `SHOW CON_NAME` is CDB$ROOT.
2. Run [01_create_pdb.sql](database/setup/01_create_pdb.sql) only if the PDB does not exist; choose a strong local password at the hidden prompt. Adjust the Oracle datafile paths to match your installation.
3. Run [02_create_user.sql](database/setup/02_create_user.sql), then [03_tablespaces.sql](database/setup/03_tablespaces.sql) in the new PDB. These set owner privileges, tablespaces and quotas.
4. Run [04_archive_log.sql](database/setup/04_archive_log.sql) only if the CDB is not already in ARCHIVELOG mode, from CDB$ROOT as SYSDBA during an approved maintenance period. It restarts the entire CDB. Do not run it within the PDB or unnecessarily.
5. Run [05_verify.sql](database/setup/05_verify.sql) from CDB$ROOT as SYSDBA. Connect SQL Developer as CREDO_ADMIN with the PDB service, not the CDB root.

### Phase IV - tables and data

6. Run database/ddl/01_create_tables.sql, 02_constraints.sql, 03_indexes.sql and 04_views.sql in order as CREDO_ADMIN. The two junction foreign keys are changed to ON DELETE CASCADE by the second file.
7. Run database/dml/05_staging_load.sql. In SQL Developer find STG_FAULT_EVENTS under Tables, right-click Import Data, select the actual fault_events_english.csv, use CSV with header and map the 33 columns by name. Check the staging row count is nonzero.
8. Run database/dml/06_clean.sql, review missing/invalid value queries, then 07_load_tables.sql once. Parent tables load before child tables. Source fault_code is stored as fault_id.
9. Run database/tests/08_constraint_tests.sql, 09_cascade_tests.sql, 10_validation.sql, and queries/test_queries.sql. Capture actual counts and PDB results before installing calendar triggers.

### Phase V - PL/SQL

10. Run plsql/00_preflight.sql. If successful, open plsql/00_install.sql as a saved file; F5 compiles functions 01–04, procedures 05–08 and package 09–10. If nested @@ paths fail, execute numbered source files individually in order. See [Phase V README](plsql/README.md).
11. Run tests/00_run_tests.sql or individually tests/01_compile_check.sql, 02_business_tests.sql, 03_transaction_tests.sql. Run plsql/analytics/00_run_analytics.sql or analytics 11–15 individually. Complete ordinary write tests before Phase VI triggers are installed.

### Phase VI - triggers, security and auditing

12. Run plsql/triggers/00_preflight.sql, then 00_install_phase6.sql, or 00_install_all_in_one.sql. Verify 10 valid objects and six enabled triggers. Complete tests/phase6/00_capture_owner_tests.sql (or individual owner test scripts) and audit/holiday queries in queries/phase6/.
13. As SYSDBA from CDB$ROOT run security/phase6/01_sys_create_roles_users.sql once. If the accounts and roles exist, run 01b_sys_verify_and_grant.sql instead. Reconnect owner and run 02_owner_grant_privileges.sql. As SYSDBA, run 03_sys_native_audit.sql once.
14. Use separate GF_EMP_TEST and GF_VIEW_TEST PDB connections to execute security/phase6/04_employee_test.sql and 05_viewer_test.sql. Expected permission errors are evidence. As owner review queries/phase6/01_audit_log.sql; as SYSDBA run 03_native_audit_sys.sql from root.
15. Use trace/00_trace_and_format.sql in SQL*Plus on the Oracle host, or run trace/01_transaction_A.sql and 02_transaction_B.sql in fresh owner sessions and format the .trc files with TKPROF. See the [trace scripts and output](trace/), [measured comparison](trace/comparison.md) and [Phase VI report](docs/phase6_report.pdf). The actual reports are present in trace/. The Phase VI screenshots are in [screenshots/phase_6/](screenshots/phase_6/); the report embeds seven authentic screenshots. The rule/audit test summary and SQL injection passed. The Phase VII [privilege test](screenshots/phase_7/04_privileges.png) shows ORA-01031 (insufficient privileges); show GF_VIEW_TEST and the PDB name during the live defence because they are cropped out of that screenshot. The [employee audit evidence](innovation/screenshots/03_app_audit.png) shows both a denied vehicle DELETE and a denied fault-event UPDATE.

### Phase VII - innovation and defence

16. Open [02_grant_dashboard_access.sql](innovation/02_grant_dashboard_access.sql) as CREDO_ADMIN and execute it. Double-click [START_DASHBOARD.bat](innovation/START_DASHBOARD.bat) on Windows. Follow the [innovation instructions](innovation/README.md). Use the existing GF_EMP_TEST account and enter its password locally.
17. Run tests/phase7/01_live_demo.sql in a new owner session. The allowed weekend is simulated only for this controlled test; the denied weekday attempt is logged. The procedure changes disposable transaction state and the script rolls it back. Compare your output with the [Phase VII evidence](screenshots/phase_7/).
18. Open the innovation, show its real data, and attempt an update on a prohibited date. Review the owner audit log. Open the [final presentation](docs/presentation/I_20252SEN031_Credo_GarageFlow_presentation.pptx) and [data pipeline](docs/pipeline/data_pipeline.png).

## 6. PL/SQL, triggers and security

| Object | Purpose |
|---|---|
| PR_REGISTER_VEHICLE | Registers a vehicle with an existing model. |
| PR_RECORD_FAULT | Records a new fault event with valid IDs and severity. |
| PR_UPDATE_FAULT_SEVERITY | Corrects severity and returns the old value. |
| PR_REVIEW_FAULTS | Uses an explicit cursor and bulk processing to review high severity faults. |
| FN_VALID_SEVERITY / FN_FAULT_NAME | Validate the severity range and look up a fault name. |
| FN_VEHICLE_FAULT_COUNT / FN_VEHICLE_AVG_SEVERITY | Calculate fault count and average severity. |
| PKG_GARAGEFLOW | Registers a vehicle and its fault as a transaction; caller controls COMMIT. |
| Analytics | DENSE_RANK, ROW_NUMBER, LAG, SUM OVER and RANK report fault counts and trends. |
| FN_GF_BLOCK_REASON / PKG_GF_GUARD | Decide whether the date allows DML; maintain an independent audit entry. |
| Five simple triggers and one compound trigger | Deny weekday/holiday INSERT, UPDATE and DELETE; count fault-event rows per statement. |
| GF_AUDIT_LOG / HOLIDAYS | Preserve allowed/denied attempts and holiday calendar. |
| Roles and FN_GF_FAULT_MATCHES | Limit employee/viewer access; static parameterized lookup prevents SQL injection. |

Employee and viewer roles cannot edit the audit log or calendar or use the owner-only date simulation. An autonomous transaction preserves the audit record even if a business update rolls back. See [Phase VI README](README_PHASE_VI.md), including its test instructions, and [actual results](tests/phase6/actual_results.txt).

## 7. Innovation

**Option:** User interface. The Phase 0 proposal named APEX; the prepared Phase VII implementation instead uses Windows PowerShell 5.1, WinForms and SQL*Plus 21c (already available on the Oracle PC), avoiding APEX setup and the earlier Python installation problem.

The GarageFlow dashboard provides a live overview, vehicle management and fault-event management. An employee can retrieve fault history, count a vehicle's faults, register vehicles, record faults and request updates or deletions. The interface connects to the real PDB as GF_EMP_TEST with restricted grants; it does not bypass database triggers or store passwords. The live dashboard displays 936 vehicles, 29,431 fault events, 4,992 high-severity events and 19 vehicle models. The application and audit screenshots confirm denied weekday modifications. The controlled owner rehearsal verifies a successful severity update on a simulated non-holiday weekend and rollback, preserving business data.

- [Innovation source and connection guide](innovation/README.md)
- [Live fault history](innovation/screenshots/01_live_fault_history.png)
- [Denied update](innovation/screenshots/02_denied_update.png)
- [Live dashboard](screenshots/phase_7/01_live_dashboard.png)
- [Procedure and function test](screenshots/phase_7/02_procedure_function.png)
- [Denied operations](screenshots/phase_7/03_denied_and_audit.png)
- [Employee audit log](innovation/screenshots/03_app_audit.png)
- [Privilege test](screenshots/phase_7/04_privileges.png)

## 8. Data pipeline

Raw CSV files → dataset quality checks and 3NF design → Oracle PDB and tablespaces → English working CSV, staging, cleaning and loading → PL/SQL and window queries → triggers, roles and audit log → live desktop app → fault history, reports and management decisions.

![GarageFlow data pipeline](docs/pipeline/data_pipeline.png)

[Editable diagrams.net pipeline](docs/pipeline/data_pipeline.drawio) · [Exported diagram](docs/pipeline/data_pipeline.png). The pipeline has eight stages and belongs on slide 9. The source stage covers Phases 0 and II.

## 9. Challenges and future work

**Challenges:** The source contained Chinese labels, repeated information, multi-value tool fields and different vehicle ID formats. English translation, staging checks, and six normalized business tables helped organize them. During database setup the CDB ARCHIVELOG command failed within the PDB; switching to CDB$ROOT resolved it. Existing role names and self-grant errors in Phase VI required SYSDBA verification. Python was missing on Windows, so TKPROF was run manually through Command Prompt to produce both real trace reports.

**Future work:** Add customers, work orders, mechanic assignments, spare-parts inventory, billing and payments as a separate extension. Add routine official holiday-calendar updates, stronger credential handling for deployed clients and comparable repeated performance tests. A web application can follow after the desktop app has been demonstrated.

## 10. Final presentation

[Final PowerPoint presentation](docs/presentation/I_20252SEN031_Credo_GarageFlow_presentation.pptx). The earlier proposal is retained for reference. Email the final .pptx and GitHub link to eric.maniraguha@auca.ac.rw before the exam. Show the application live rather than a static picture. The final rehearsal includes the PDB name, procedure and function, denied action with audit log, role and SQL injection tests, innovation and your data pipeline.

## 11. References (APA)

Zheng, Y.-J. (2026). *Chinese Vehicle Fleet Fault Association Dataset* (Version 1) [Data set]. Mendeley Data. https://doi.org/10.17632/r98g7g6k5t.1

National Institute of Statistics of Rwanda. (n.d.). *ICT, water, sanitation, energy, tourism and transport*. https://www.statistics.gov.rw/statistical-publications/ict-water-sanitation-energy-tourism-and-transport

Oracle. (2021). *Oracle Database PL/SQL language reference, 21c*. https://docs.oracle.com/en/database/oracle/oracle-database/21/lnpls/

Oracle. (2021). *Oracle Database security guide, 21c*. https://docs.oracle.com/en/database/oracle/oracle-database/21/dbseg/

Republic of Rwanda. (2017). *Presidential Order No. 54 of 2017 determining official public holidays*. Official Gazette No. 11. https://rwandalii.org/akn/rw/act/po/2017/54/eng%402017-03-13

## 12. Defence checklist

- [x] Oracle database scripts, six-table design, PL/SQL, triggers, security and TKPROF output.
- [x] Live desktop app and screenshots of fault history and a denied update.
- [x] Editable pipeline, exported PNG and PowerPoint uploaded.
- [ ] Confirm the Phase I published diagram opens publicly and contains swimlanes; use the same diagram on slide 5.
- [x] Source-stage label corrected to Phases 0 and II in the standalone pipeline.
- [x] [Phase VII screenshots](screenshots/phase_7/) and [employee audit evidence](innovation/screenshots/03_app_audit.png) uploaded.
- [ ] Show the viewer username and PDB name alongside the permission test during the defence.
- [ ] Rehearse the live defence and submit the final presentation to the instructor.

The English working CSV is kept locally; a fresh installation requires that file.

Never publish database passwords. The previous PDB setup script contained a literal password, so rotate any still-active exposed credential locally and avoid reusing it. Removing it from the latest file does not remove Git history.
