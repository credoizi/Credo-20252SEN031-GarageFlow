-- GarageFlow - Vehicle Repair Management System
-- Student: Bizimana Credo | ID: 20252SEN031 | Group: I

-- One audit attempt per statement; shared state counts affected rows.
CREATE OR REPLACE TRIGGER trg_gf_fault_event_guard
FOR INSERT OR UPDATE OR DELETE ON fault_event
COMPOUND TRIGGER
    g_audit_id NUMBER;
    g_rows NUMBER := 0;
    BEFORE STATEMENT IS
        v_op VARCHAR2(6);
    BEGIN
        IF INSERTING THEN v_op := 'INSERT';
        ELSIF UPDATING THEN v_op := 'UPDATE';
        ELSE v_op := 'DELETE';
        END IF;
        pkg_gf_guard.check_and_log('FAULT_EVENT',v_op,g_audit_id);
    END BEFORE STATEMENT;
    AFTER EACH ROW IS
    BEGIN
        g_rows := g_rows+1;
    END AFTER EACH ROW;
    AFTER STATEMENT IS
    BEGIN
        pkg_gf_guard.finish_audit(g_audit_id,g_rows);
    END AFTER STATEMENT;
END trg_gf_fault_event_guard;
/
SHOW ERRORS TRIGGER trg_gf_fault_event_guard
