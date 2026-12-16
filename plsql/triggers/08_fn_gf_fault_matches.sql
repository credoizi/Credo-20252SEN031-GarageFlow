-- GarageFlow - Vehicle Repair Management System
-- Student: Bizimana Credo | ID: 20252SEN031 | Group: I

-- Static SQL: parameter is treated as data instead of executable SQL.
CREATE OR REPLACE FUNCTION fn_gf_fault_matches(p_fault_name IN VARCHAR2)
RETURN NUMBER AUTHID DEFINER IS
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM fault_type WHERE fault_name=p_fault_name;
    RETURN v_count;
END;
/
SHOW ERRORS FUNCTION fn_gf_fault_matches
