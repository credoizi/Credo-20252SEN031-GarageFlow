-- GarageFlow - Vehicle Repair Management System
-- Student: Bizimana Credo | Student ID: 20252SEN031 | Group: I
-- Course: INSY 8311 - Database Development with PL/SQL
-- Phase VI - Advanced Programming and Auditing | Oracle 21c

-- Run as CREDO_ADMIN in the GarageFlow PDB after roles exist.
SHOW USER
SHOW CON_NAME
GRANT SELECT ON vehicle_model TO gf_employee_role,gf_viewer_role;
GRANT SELECT ON vehicle TO gf_employee_role,gf_viewer_role;
GRANT SELECT ON fault_type TO gf_employee_role,gf_viewer_role;
GRANT SELECT ON tool TO gf_employee_role,gf_viewer_role;
GRANT SELECT ON fault_type_tool TO gf_employee_role,gf_viewer_role;
GRANT SELECT ON fault_event TO gf_employee_role,gf_viewer_role;
GRANT INSERT,UPDATE,DELETE ON vehicle TO gf_employee_role;
GRANT INSERT,UPDATE,DELETE ON fault_event TO gf_employee_role;
GRANT EXECUTE ON fn_gf_fault_matches TO gf_employee_role,gf_viewer_role;
-- No employee/viewer access to holidays, audit log or test-date package.
SELECT grantee,table_name,privilege
FROM user_tab_privs_made
WHERE grantee IN ('GF_EMPLOYEE_ROLE','GF_VIEWER_ROLE','PUBLIC')
ORDER BY grantee,table_name,privilege;
