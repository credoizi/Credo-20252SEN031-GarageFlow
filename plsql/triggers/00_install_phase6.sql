-- GarageFlow - Vehicle Repair Management System
-- Student: Bizimana Credo | ID: 20252SEN031 | Group: I

-- Save this script and run with F5 after committing/rolling back other work.
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK
SET SERVEROUTPUT ON
SET DEFINE OFF
@@00_preflight.sql
@@01_create_audit_tables.sql
@@02_seed_holidays.sql
@@03_fn_gf_block_reason.sql
@@04_pkg_gf_guard_spec.sql
@@05_pkg_gf_guard_body.sql
@@06_simple_triggers.sql
@@07_compound_trigger.sql
@@08_fn_gf_fault_matches.sql
@@09_verify_objects.sql
SET DEFINE ON
WHENEVER SQLERROR CONTINUE
