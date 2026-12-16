-- GarageFlow - Vehicle Repair Management System
-- Student: Bizimana Credo | ID: 20252SEN031 | Group: I

-- Return NULL only for a non-holiday weekend. ISO week starts on Monday.
CREATE OR REPLACE FUNCTION fn_gf_block_reason(p_date IN DATE DEFAULT NULL)
RETURN VARCHAR2 AUTHID DEFINER IS
    v_day DATE;
    v_holiday holidays.holiday_name%TYPE;
BEGIN
    IF p_date IS NULL THEN
        SELECT TRUNC(CAST(SYSTIMESTAMP AT TIME ZONE '+02:00' AS DATE)) INTO v_day FROM dual;
    ELSE
        v_day := TRUNC(p_date);
    END IF;
    BEGIN
        SELECT holiday_name INTO v_holiday FROM holidays WHERE holiday_date=v_day;
        RETURN 'HOLIDAY: '||v_holiday;
    EXCEPTION WHEN NO_DATA_FOUND THEN NULL;
    END;
    IF v_day-TRUNC(v_day,'IW') BETWEEN 0 AND 4 THEN
        RETURN 'WEEKDAY (Monday-Friday)';
    END IF;
    RETURN NULL;
END;
/
SHOW ERRORS FUNCTION fn_gf_block_reason
