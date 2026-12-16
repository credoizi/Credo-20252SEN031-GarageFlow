-- GarageFlow - Vehicle Repair Management System
-- Student: Bizimana Credo | ID: 20252SEN031 | Group: I

-- IN OUT p_severity: new severity on entry, previous severity on success.
CREATE OR REPLACE PROCEDURE pr_update_fault_severity (
    p_event_id IN fault_event.event_id%TYPE,
    p_severity IN OUT fault_event.severity%TYPE
)
IS
    v_old_severity fault_event.severity%TYPE;
    e_invalid_input EXCEPTION;
BEGIN
    SAVEPOINT gf_severity_update;
    IF TRIM(p_event_id) IS NULL OR fn_valid_severity(p_severity) = 0 THEN
        RAISE e_invalid_input;
    END IF;

    SELECT severity INTO v_old_severity
    FROM fault_event WHERE event_id = TRIM(p_event_id)
    FOR UPDATE;

    UPDATE fault_event
    SET severity = p_severity
    WHERE event_id = TRIM(p_event_id);

    p_severity := v_old_severity;
EXCEPTION
    WHEN e_invalid_input THEN
        ROLLBACK TO gf_severity_update;
        RAISE_APPLICATION_ERROR(-20021,'Event ID and integer severity 1-5 are required.');
    WHEN NO_DATA_FOUND THEN
        ROLLBACK TO gf_severity_update;
        RAISE_APPLICATION_ERROR(-20024,'Event ID not found.');
    WHEN OTHERS THEN
        ROLLBACK TO gf_severity_update;
        RAISE_APPLICATION_ERROR(-20029,'Severity update failed: '||SUBSTR(SQLERRM,1,400));
END;
/
SHOW ERRORS PROCEDURE pr_update_fault_severity
