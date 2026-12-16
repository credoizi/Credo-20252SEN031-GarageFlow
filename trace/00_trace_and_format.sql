-- GarageFlow - Vehicle Repair Management System
-- Student: Bizimana Credo | Student ID: 20252SEN031 | Group: I
-- Course: INSY 8311 - Database Development with PL/SQL
-- Phase VI - Advanced Programming and Auditing | Oracle 21c

-- OPTIONAL all-in-one SQL*Plus script. No Python or PowerShell needed.
-- From Windows CMD, change to the repository trace folder first.
-- Start a NEW SQL*Plus session as CREDO_ADMIN in the GarageFlow PDB.
-- TKPROF must be on PATH (where tkprof in CMD). The database must be local.
-- This runs both separate transactions in one session; use separate
-- sessions and the manual procedure in README.md for independent trials.
-- Do not run with pending unrelated DML. Trace files are retained on the host.
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK
SET SERVEROUTPUT ON
SET DEFINE ON
SET VERIFY OFF
SET AUTOCOMMIT OFF
SHOW USER
SHOW CON_NAME
BEGIN
    IF SYS_CONTEXT('USERENV','SESSION_USER') <> 'CREDO_ADMIN'
       OR SYS_CONTEXT('USERENV','CON_NAME') <> 'I_20252SEN031_CREDO_GF_DB' THEN
        RAISE_APPLICATION_ERROR(-20100,'Connect as CREDO_ADMIN in the GarageFlow PDB.');
    END IF;
END;
/
PROMPT Running transaction A (one row)
@@01_transaction_A.sql
COLUMN gf_trace_path NEW_VALUE gf_trace_A NOPRINT
SELECT value AS gf_trace_path FROM v$diag_info WHERE name='Default Trace File';
PROMPT Formatting trace A: &gf_trace_A
HOST tkprof "&gf_trace_A" "transaction_A.txt" sys=yes aggregate=yes
UNDEFINE gf_trace_A

PROMPT Running transaction B (up to 50 rows)
@@02_transaction_B.sql
COLUMN gf_trace_path NEW_VALUE gf_trace_B NOPRINT
SELECT value AS gf_trace_path FROM v$diag_info WHERE name='Default Trace File';
PROMPT Formatting trace B: &gf_trace_B
HOST tkprof "&gf_trace_B" "transaction_B.txt" sys=yes aggregate=yes
UNDEFINE gf_trace_B
COLUMN gf_trace_path CLEAR
SET VERIFY ON
PROMPT Check that both transaction_A.txt and transaction_B.txt exist and contain TKPROF totals.
PROMPT If HOST failed, use the displayed trace paths and CMD commands in README.md.
WHENEVER SQLERROR CONTINUE
