-- GarageFlow - Vehicle Repair Management System
-- Student: Bizimana Credo | Student ID: 20252SEN031 | Group: I
-- Run as CREDO_ADMIN in I_20252SEN031_CREDO_GF_DB only.
-- Existing Phase VI user GF_EMP_TEST and role GF_EMPLOYEE_ROLE required.
SET SERVEROUTPUT ON
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK
SHOW USER
SHOW CON_NAME
BEGIN
  IF SYS_CONTEXT('USERENV','SESSION_USER') <> 'CREDO_ADMIN'
     OR SYS_CONTEXT('USERENV','CON_NAME') <> 'I_20252SEN031_CREDO_GF_DB' THEN
    RAISE_APPLICATION_ERROR(-20100,'Connect to GarageFlow as CREDO_ADMIN.');
  END IF;
END;
/
GRANT EXECUTE ON pr_update_fault_severity TO gf_employee_role;
GRANT EXECUTE ON fn_vehicle_fault_count TO gf_employee_role;

SELECT grantee,table_name,privilege FROM user_tab_privs_made
WHERE grantee='GF_EMPLOYEE_ROLE'
AND table_name IN ('PR_UPDATE_FAULT_SEVERITY','FN_VEHICLE_FAULT_COUNT')
ORDER BY table_name;
WHENEVER SQLERROR CONTINUE
