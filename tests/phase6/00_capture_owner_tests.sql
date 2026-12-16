-- GarageFlow - Vehicle Repair Management System
-- Student: Bizimana Credo | Student ID: 20252SEN031 | Group: I

-- Run from a fresh CREDO_ADMIN worksheet with no pending changes.
-- F5 executes this saved script. Test business rows are rolled back;
-- the independent audit records are deliberately retained.
-- The spool file is written to the SQL client working directory.
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK
SET SERVEROUTPUT ON SIZE UNLIMITED
SET AUTOCOMMIT OFF
SET ECHO OFF
SET LINESIZE 180
SET PAGESIZE 100
SHOW USER
SHOW CON_NAME

BEGIN
    IF SYS_CONTEXT('USERENV','SESSION_USER') <> 'CREDO_ADMIN'
       OR SYS_CONTEXT('USERENV','CON_NAME') <> 'I_20252SEN031_CREDO_GF_DB' THEN
        RAISE_APPLICATION_ERROR(-20100,'Use CREDO_ADMIN in the GarageFlow PDB.');
    END IF;
END;
/
SPOOL phase6_owner_evidence.txt
SHOW USER
SHOW CON_NAME
PROMPT === 1. VALID OBJECTS AND ENABLED TRIGGERS ===
@@../../plsql/triggers/09_verify_objects.sql

PROMPT === 2. HOLIDAY CALENDAR ===
@@../../queries/phase6/02_holidays.sql

PROMPT === 3. WEEKDAY, WEEKEND, HOLIDAY AND ROLLBACK TESTS ===
@@01_rule_and_audit_tests.sql

PROMPT === 4. AUDIT LOG ===
@@../../queries/phase6/01_audit_log.sql

PROMPT === 5. SQL INJECTION TEST ===
@@02_injection_test.sql

PROMPT Owner tests finished. Capture actual results and screenshots.
SPOOL OFF
WHENEVER SQLERROR CONTINUE
