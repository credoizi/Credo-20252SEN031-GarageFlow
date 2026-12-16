-- GarageFlow - Vehicle Repair Management System
-- Student: Bizimana Credo | Student ID: 20252SEN031 | Group: I
-- Course: INSY 8311 - Database Development with PL/SQL
-- Phase VI - Advanced Programming and Auditing | Oracle 21c

-- Run as SYSDBA after employee/viewer tests.
ALTER SESSION SET CONTAINER=I_20252SEN031_CREDO_GF_DB;
SHOW CON_NAME
EXEC SYS.DBMS_AUDIT_MGMT.FLUSH_UNIFIED_AUDIT_TRAIL;
SELECT event_timestamp,dbusername,object_schema,object_name,action_name,
       return_code,unified_audit_policies
FROM unified_audit_trail
WHERE (unified_audit_policies LIKE '%GF_PHASE6_FAILED_DML%'
       OR dbusername IN ('GF_EMP_TEST','GF_VIEW_TEST'))
  AND return_code<>0
ORDER BY event_timestamp DESC FETCH FIRST 30 ROWS ONLY;
-- 1031 = insufficient privileges. Other nonzero codes are failures.
-- Actual capture depends on Oracle configuration and object resolution.
