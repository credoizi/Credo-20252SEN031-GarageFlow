-- GarageFlow - Vehicle Repair Management System
-- Student: Bizimana Credo | Student ID: 20252SEN031 | Group: I
-- Course: INSY 8311 - Database Development with PL/SQL
-- Phase VI - Advanced Programming and Auditing | Oracle 21c

-- Run ONCE as SYSDBA from root. Supplements trigger audit for failed DML.
ALTER SESSION SET CONTAINER=I_20252SEN031_CREDO_GF_DB;
SHOW CON_NAME
CREATE AUDIT POLICY gf_phase6_failed_dml ACTIONS
    INSERT ON credo_admin.vehicle_model,
    UPDATE ON credo_admin.vehicle_model,
    DELETE ON credo_admin.vehicle_model,
    INSERT ON credo_admin.vehicle,
    UPDATE ON credo_admin.vehicle,
    DELETE ON credo_admin.vehicle,
    INSERT ON credo_admin.fault_type,
    UPDATE ON credo_admin.fault_type,
    DELETE ON credo_admin.fault_type,
    INSERT ON credo_admin.tool,
    UPDATE ON credo_admin.tool,
    DELETE ON credo_admin.tool,
    INSERT ON credo_admin.fault_type_tool,
    UPDATE ON credo_admin.fault_type_tool,
    DELETE ON credo_admin.fault_type_tool,
    INSERT ON credo_admin.fault_event,
    UPDATE ON credo_admin.fault_event,
    DELETE ON credo_admin.fault_event;
AUDIT POLICY gf_phase6_failed_dml WHENEVER NOT SUCCESSFUL;
SELECT policy_name,enabled_option,entity_name,success,failure
FROM audit_unified_enabled_policies WHERE policy_name='GF_PHASE6_FAILED_DML';
