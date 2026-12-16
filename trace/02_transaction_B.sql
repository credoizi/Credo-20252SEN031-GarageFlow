-- GarageFlow - Vehicle Repair Management System
-- Student: Bizimana Credo | Student ID: 20252SEN031 | Group: I
-- Course: INSY 8311 - Database Development with PL/SQL
-- Phase VI - Advanced Programming and Auditing | Oracle 21c

-- Batch correction of up to 50 events in one statement.
-- Run in a new owner session with no pending changes.
-- Business data is rolled back; audit records remain.
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK
SET AUTOCOMMIT OFF
SET SERVEROUTPUT ON
SHOW USER
SHOW CON_NAME
EXEC pkg_gf_guard.set_test_date(DATE '2027-01-09');
ALTER SESSION SET TRACEFILE_IDENTIFIER='GF_PHASE6_B';
EXEC DBMS_SESSION.SESSION_TRACE_ENABLE(waits=>TRUE,binds=>FALSE);
UPDATE fault_event
SET severity=CASE WHEN severity=5 THEN 4 ELSE severity+1 END
WHERE event_id IN (SELECT event_id FROM fault_event WHERE ROWNUM<=50);
ROLLBACK;
EXEC DBMS_SESSION.SESSION_TRACE_DISABLE;
EXEC pkg_gf_guard.clear_test_date;
SELECT value AS trace_file FROM v$diag_info WHERE name='Default Trace File';
