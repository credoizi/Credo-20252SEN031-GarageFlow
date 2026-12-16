-- GarageFlow - Vehicle Repair Management System
-- Student: Bizimana Credo | ID: 20252SEN031 | Group: I

CREATE OR REPLACE FUNCTION fn_fault_name (
    p_fault_id IN fault_type.fault_id%TYPE
) RETURN VARCHAR2
IS
    v_name fault_type.fault_name%TYPE;
    e_empty_key EXCEPTION;
BEGIN
    IF TRIM(p_fault_id) IS NULL THEN RAISE e_empty_key; END IF;
    SELECT fault_name INTO v_name
    FROM fault_type WHERE fault_id = TRIM(p_fault_id);
    RETURN v_name;
EXCEPTION
    WHEN e_empty_key OR NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20011, 'Fault ID not found.');
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20019, 'Fault lookup failed: '||SUBSTR(SQLERRM,1,400));
END;
/
SHOW ERRORS FUNCTION fn_fault_name
