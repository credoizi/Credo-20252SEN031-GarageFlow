-- GarageFlow - Vehicle Repair Management System
-- Student: Bizimana Credo | Student ID: 20252SEN031 | Group: I
-- Course: INSY 8311 - Database Development with PL/SQL
-- Phase VI - Advanced Programming and Auditing | Oracle 21c

-- Recovery only if the roles and test users were already created.
-- Run as SYSDBA. Does not create/drop accounts or reset passwords.
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK
SET SERVEROUTPUT ON
BEGIN
    IF SYS_CONTEXT('USERENV','SESSION_USER') <> 'SYS'
       OR SYS_CONTEXT('USERENV','ISDBA') <> 'TRUE' THEN
        RAISE_APPLICATION_ERROR(-20112,'Run as SYSDBA in SQL*Plus.');
    END IF;
END;
/
ALTER SESSION SET CONTAINER=I_20252SEN031_CREDO_GF_DB;
SHOW USER
SHOW CON_NAME
DECLARE
    v_roles NUMBER;
    v_users NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_roles FROM dba_roles
    WHERE role IN ('GF_EMPLOYEE_ROLE','GF_VIEWER_ROLE');
    SELECT COUNT(*) INTO v_users FROM dba_users
    WHERE username IN ('GF_EMP_TEST','GF_VIEW_TEST');
    IF v_roles<>2 OR v_users<>2 THEN
        RAISE_APPLICATION_ERROR(-20114,'Expected both roles and both test users; inspect missing accounts as SYS.');
    END IF;
END;
/
GRANT CREATE SESSION TO gf_emp_test,gf_view_test;
GRANT gf_employee_role TO gf_emp_test;
GRANT gf_viewer_role TO gf_view_test;
GRANT SELECT ON sys.v_$diag_info TO credo_admin;
GRANT ALTER SESSION TO credo_admin;
SELECT role FROM dba_roles WHERE role IN ('GF_EMPLOYEE_ROLE','GF_VIEWER_ROLE');
SELECT username FROM dba_users WHERE username IN ('GF_EMP_TEST','GF_VIEW_TEST');
SELECT grantee,granted_role FROM dba_role_privs
WHERE grantee IN ('GF_EMP_TEST','GF_VIEW_TEST');
PROMPT Existing accounts verified and grants applied.
WHENEVER SQLERROR CONTINUE
