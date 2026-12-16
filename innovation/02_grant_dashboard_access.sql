-- GarageFlow - Vehicle Repair Management System
-- Student: Bizimana Credo | Student ID: 20252SEN031 | Group: I
-- Execute as CREDO_ADMIN in the existing GarageFlow PDB. No table changes.
SET SERVEROUTPUT ON
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK
SHOW USER
SHOW CON_NAME
BEGIN
    IF SYS_CONTEXT('USERENV','SESSION_USER') <> 'CREDO_ADMIN'
       OR SYS_CONTEXT('USERENV','CON_NAME') <> 'I_20252SEN031_CREDO_GF_DB' THEN
        RAISE_APPLICATION_ERROR(-20100,'Connect as CREDO_ADMIN to GarageFlow PDB.');
    END IF;
END;
/
-- Existing restricted employee already has vehicle/fault-event DML grants.
-- Allow the two existing Phase V create procedures and retain the earlier app calls.
GRANT EXECUTE ON pr_register_vehicle TO gf_employee_role;
GRANT EXECUTE ON pr_record_fault TO gf_employee_role;
GRANT EXECUTE ON pr_update_fault_severity TO gf_employee_role;
GRANT EXECUTE ON fn_vehicle_fault_count TO gf_employee_role;
SELECT grantee,table_name,privilege FROM user_tab_privs_made
WHERE grantee='GF_EMPLOYEE_ROLE'
AND table_name IN ('PR_REGISTER_VEHICLE','PR_RECORD_FAULT','PR_UPDATE_FAULT_SEVERITY','FN_VEHICLE_FAULT_COUNT')
AND privilege='EXECUTE'
ORDER BY table_name;
WHENEVER SQLERROR CONTINUE
