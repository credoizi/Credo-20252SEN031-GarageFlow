-- GarageFlow - Vehicle Repair Management System
-- Student: Bizimana Credo | Student ID: 20252SEN031 | Group: I
-- Course: INSY 8311 - Database Development with PL/SQL
-- Phase VI - Advanced Programming and Auditing | Oracle 21c

-- Run ONCE in SQL*Plus from CDB$ROOT as SYSDBA, not as CREDO_ADMIN.
-- Enter strong unique passwords locally. Avoid double quotes and ampersands.
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK
SET DEFINE ON
SET VERIFY OFF
SET ECHO OFF
BEGIN
    IF SYS_CONTEXT('USERENV','SESSION_USER') <> 'SYS'
       OR SYS_CONTEXT('USERENV','ISDBA') <> 'TRUE' THEN
        RAISE_APPLICATION_ERROR(-20112,'Run in SQL*Plus as SYSDBA, not CREDO_ADMIN.');
    END IF;
END;
/
ALTER SESSION SET CONTAINER=I_20252SEN031_CREDO_GF_DB;
SHOW USER
SHOW CON_NAME
DECLARE
    v_existing NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_existing FROM dba_roles
    WHERE role IN ('GF_EMPLOYEE_ROLE','GF_VIEWER_ROLE');
    IF v_existing > 0 THEN
        RAISE_APPLICATION_ERROR(-20113,'Roles already exist; inspect them and use 01b_sys_verify_and_grant.sql if both test accounts exist.');
    END IF;
    SELECT COUNT(*) INTO v_existing FROM dba_users
    WHERE username IN ('GF_EMP_TEST','GF_VIEW_TEST','GF_EMPLOYEE_ROLE','GF_VIEWER_ROLE');
    IF v_existing > 0 THEN
        RAISE_APPLICATION_ERROR(-20113,'One or more names already exist. Inspect the accounts; do not recreate or drop them.');
    END IF;
END;
/
CREATE ROLE gf_employee_role;
CREATE ROLE gf_viewer_role;
ACCEPT emp_password CHAR PROMPT 'New password for GF_EMP_TEST: ' HIDE
CREATE USER gf_emp_test IDENTIFIED BY "&emp_password";
UNDEFINE emp_password
ACCEPT view_password CHAR PROMPT 'New password for GF_VIEW_TEST: ' HIDE
CREATE USER gf_view_test IDENTIFIED BY "&view_password";
UNDEFINE view_password
GRANT CREATE SESSION TO gf_emp_test,gf_view_test;
GRANT gf_employee_role TO gf_emp_test;
GRANT gf_viewer_role TO gf_view_test;
-- Diagnostic path access for the schema owner's trace demonstration.
GRANT SELECT ON sys.v_$diag_info TO credo_admin;
GRANT ALTER SESSION TO credo_admin;
PROMPT Roles and test users created. Run owner grants next.
SET VERIFY ON
WHENEVER SQLERROR CONTINUE
