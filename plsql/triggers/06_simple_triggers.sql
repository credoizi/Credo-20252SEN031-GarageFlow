-- GarageFlow - Vehicle Repair Management System
-- Student: Bizimana Credo | ID: 20252SEN031 | Group: I

-- Five simple statement-level triggers.

CREATE OR REPLACE TRIGGER trg_gf_vehicle_model_guard
BEFORE INSERT OR UPDATE OR DELETE ON vehicle_model
DECLARE
    v_op VARCHAR2(6);
    v_audit_id NUMBER;
BEGIN
    IF INSERTING THEN v_op := 'INSERT';
    ELSIF UPDATING THEN v_op := 'UPDATE';
    ELSE v_op := 'DELETE';
    END IF;
    pkg_gf_guard.check_and_log('VEHICLE_MODEL',v_op,v_audit_id);
END;
/
SHOW ERRORS TRIGGER trg_gf_vehicle_model_guard

CREATE OR REPLACE TRIGGER trg_gf_vehicle_guard
BEFORE INSERT OR UPDATE OR DELETE ON vehicle
DECLARE
    v_op VARCHAR2(6);
    v_audit_id NUMBER;
BEGIN
    IF INSERTING THEN v_op := 'INSERT';
    ELSIF UPDATING THEN v_op := 'UPDATE';
    ELSE v_op := 'DELETE';
    END IF;
    pkg_gf_guard.check_and_log('VEHICLE',v_op,v_audit_id);
END;
/
SHOW ERRORS TRIGGER trg_gf_vehicle_guard

CREATE OR REPLACE TRIGGER trg_gf_fault_type_guard
BEFORE INSERT OR UPDATE OR DELETE ON fault_type
DECLARE
    v_op VARCHAR2(6);
    v_audit_id NUMBER;
BEGIN
    IF INSERTING THEN v_op := 'INSERT';
    ELSIF UPDATING THEN v_op := 'UPDATE';
    ELSE v_op := 'DELETE';
    END IF;
    pkg_gf_guard.check_and_log('FAULT_TYPE',v_op,v_audit_id);
END;
/
SHOW ERRORS TRIGGER trg_gf_fault_type_guard

CREATE OR REPLACE TRIGGER trg_gf_tool_guard
BEFORE INSERT OR UPDATE OR DELETE ON tool
DECLARE
    v_op VARCHAR2(6);
    v_audit_id NUMBER;
BEGIN
    IF INSERTING THEN v_op := 'INSERT';
    ELSIF UPDATING THEN v_op := 'UPDATE';
    ELSE v_op := 'DELETE';
    END IF;
    pkg_gf_guard.check_and_log('TOOL',v_op,v_audit_id);
END;
/
SHOW ERRORS TRIGGER trg_gf_tool_guard

CREATE OR REPLACE TRIGGER trg_gf_fault_type_tool_guard
BEFORE INSERT OR UPDATE OR DELETE ON fault_type_tool
DECLARE
    v_op VARCHAR2(6);
    v_audit_id NUMBER;
BEGIN
    IF INSERTING THEN v_op := 'INSERT';
    ELSIF UPDATING THEN v_op := 'UPDATE';
    ELSE v_op := 'DELETE';
    END IF;
    pkg_gf_guard.check_and_log('FAULT_TYPE_TOOL',v_op,v_audit_id);
END;
/
SHOW ERRORS TRIGGER trg_gf_fault_type_tool_guard
