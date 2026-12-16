-- GarageFlow - Vehicle Repair Management System
-- Student: Bizimana Credo | ID: 20252SEN031 | Group: I


CREATE OR REPLACE FUNCTION fn_valid_severity (
    p_severity IN NUMBER
) RETURN NUMBER
IS
    e_invalid_severity EXCEPTION;
    k_min CONSTANT NUMBER := 1;
    k_max CONSTANT NUMBER := 5;
BEGIN
    IF p_severity IS NULL OR p_severity <> TRUNC(p_severity)
       OR p_severity NOT BETWEEN k_min AND k_max THEN
        RAISE e_invalid_severity;
    END IF;
    RETURN 1;
EXCEPTION
    WHEN e_invalid_severity THEN
        RETURN 0;
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20019, 'Severity validation failed: '||SUBSTR(SQLERRM,1,400));
END;
/
SHOW ERRORS FUNCTION fn_valid_severity
