-- GarageFlow - Vehicle Repair Management System
-- Student: Bizimana Credo | ID: 20252SEN031 | Group: I

-- Rerunnable: preserve existing tables and audit history.
DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM user_tables WHERE table_name='HOLIDAYS';
    IF v_count=0 THEN
        EXECUTE IMMEDIATE q'[
            CREATE TABLE holidays (
                holiday_date DATE PRIMARY KEY,
                holiday_name VARCHAR2(120) NOT NULL,
                CONSTRAINT ck_gf_holiday_midnight CHECK (holiday_date=TRUNC(holiday_date))
            ) TABLESPACE GARAGEFLOW_DATA
        ]';
    END IF;
    SELECT COUNT(*) INTO v_count FROM user_tables WHERE table_name='GF_AUDIT_LOG';
    IF v_count=0 THEN
        EXECUTE IMMEDIATE q'[
            CREATE TABLE gf_audit_log (
                audit_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                attempt_user VARCHAR2(128) NOT NULL,
                attempt_time TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP NOT NULL,
                effective_date DATE NOT NULL,
                table_name VARCHAR2(30) NOT NULL,
                operation VARCHAR2(6) NOT NULL,
                result VARCHAR2(7) NOT NULL,
                reason VARCHAR2(250) NOT NULL,
                rows_affected NUMBER,
                test_mode CHAR(1) NOT NULL,
                session_id VARCHAR2(64) NOT NULL,
                CONSTRAINT ck_gf_audit_operation CHECK (operation IN ('INSERT','UPDATE','DELETE')),
                CONSTRAINT ck_gf_audit_result CHECK (result IN ('ALLOWED','DENIED')),
                CONSTRAINT ck_gf_audit_test CHECK (test_mode IN ('Y','N'))
            ) TABLESPACE GARAGEFLOW_DATA
        ]';
    END IF;
END;
/
DESC holidays
DESC gf_audit_log