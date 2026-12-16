-- GarageFlow - Vehicle Repair Management System
-- Student: Bizimana Credo | ID: 20252SEN031 | Group: I


-- All-in-one alternative; run this OR 00_install_phase6.sql, not both.
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK
SET SERVEROUTPUT ON
SET DEFINE OFF


PROMPT Running 00_preflight.sql
SET SERVEROUTPUT ON
SHOW USER
SHOW CON_NAME
DECLARE
    v_count NUMBER;
BEGIN
    IF SYS_CONTEXT('USERENV','CON_NAME') <> 'I_20252SEN031_CREDO_GF_DB'
       OR SYS_CONTEXT('USERENV','SESSION_USER') <> 'CREDO_ADMIN' THEN
        RAISE_APPLICATION_ERROR(-20100,'Use CREDO_ADMIN in the GarageFlow PDB.');
    END IF;
    SELECT COUNT(*) INTO v_count FROM user_tables
    WHERE table_name IN ('VEHICLE_MODEL','VEHICLE','FAULT_TYPE',
                         'FAULT_EVENT','TOOL','FAULT_TYPE_TOOL');
    IF v_count <> 6 THEN
        RAISE_APPLICATION_ERROR(-20100,'Complete Phase IV first: six business tables required.');
    END IF;
    SELECT COUNT(*) INTO v_count FROM user_tab_columns
    WHERE
        (table_name = 'VEHICLE_MODEL' AND column_name IN ('MODEL_ID', 'VEHICLE_TYPE', 'FUEL_TYPE'))
        OR (table_name = 'VEHICLE' AND column_name IN ('VEHICLE_ID', 'MODEL_ID', 'OWNER_TYPE', 'PRIMARY_ROUTE'))
        OR (table_name = 'FAULT_TYPE' AND column_name IN ('FAULT_ID', 'FAULT_NAME', 'FAULT_SYSTEM', 'FAULT_CATEGORY', 'COMMON_MILEAGE', 'TYPICAL_SEASON'))
        OR (table_name = 'FAULT_EVENT' AND column_name IN ('EVENT_ID', 'VEHICLE_ID', 'FAULT_ID', 'OCCURRENCE_DATE', 'MILEAGE_AT_FAULT', 'SEVERITY', 'DIFFICULTY', 'IS_COMPOUND', 'TEMPERATURE_CELSIUS', 'PRESSURE_KPA', 'ENGINE_RPM'))
        OR (table_name = 'TOOL' AND column_name IN ('TOOL_ID', 'TOOL_NAME'))
        OR (table_name = 'FAULT_TYPE_TOOL' AND column_name IN ('FAULT_ID', 'TOOL_ID'));
    IF v_count <> 28 THEN
        RAISE_APPLICATION_ERROR(-20100,'Phase IV column mismatch; review the column list.');
    END IF;
    SELECT COUNT(*) INTO v_count FROM fault_event;
    IF v_count=0 THEN
        RAISE_APPLICATION_ERROR(-20100,'Load the Phase IV fault-event dataset first.');
    END IF;
    DBMS_OUTPUT.PUT_LINE('PREFLIGHT PASSED: six original business tables found.');
END;
/
SELECT table_name,column_name,data_type,data_length,nullable
FROM user_tab_columns
WHERE table_name IN ('VEHICLE_MODEL','VEHICLE','FAULT_TYPE','FAULT_EVENT','TOOL','FAULT_TYPE_TOOL')
ORDER BY table_name,column_id;
SELECT COUNT(*) AS loaded_fault_events FROM fault_event;


PROMPT Running 01_create_audit_tables.sql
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


PROMPT Running 02_seed_holidays.sql
-- December 2026 and upcoming January 2027.
-- Rwanda Presidential Order No. 54 of 2017 (24 February 2017), articles 3-4.
-- https://rwandalii.org/akn/rw/act/po/2017/54/eng%402017-03-13
-- Owner must review official announcements and add new dates monthly.
MERGE INTO holidays h
USING (
    SELECT DATE '2026-12-25' holiday_date, 'Christmas Day' holiday_name FROM dual UNION ALL
    SELECT DATE '2026-12-26', 'Boxing Day' FROM dual UNION ALL
    SELECT DATE '2026-12-28', 'Boxing Day observed' FROM dual UNION ALL
    SELECT DATE '2027-01-01', 'New Year''s Day' FROM dual UNION ALL
    SELECT DATE '2027-01-02', 'Day after New Year''s Day' FROM dual UNION ALL
    SELECT DATE '2027-01-04', 'Day after New Year''s Day observed' FROM dual
) s ON (h.holiday_date=s.holiday_date)
WHEN NOT MATCHED THEN INSERT(holiday_date,holiday_name)
VALUES(s.holiday_date,s.holiday_name);
COMMIT;
SELECT holiday_date,holiday_name FROM holidays ORDER BY holiday_date;


PROMPT Running 03_fn_gf_block_reason.sql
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


PROMPT Running 04_pkg_gf_guard_spec.sql
-- Do not grant this package to employees, viewers or PUBLIC.
CREATE OR REPLACE PACKAGE pkg_gf_guard AUTHID DEFINER AS
    PROCEDURE set_test_date(p_date IN DATE);
    PROCEDURE clear_test_date;
    FUNCTION effective_date RETURN DATE;
    PROCEDURE check_and_log(p_table IN VARCHAR2,p_operation IN VARCHAR2,p_audit_id OUT NUMBER);
    PROCEDURE finish_audit(p_audit_id IN NUMBER,p_rows IN NUMBER);
END pkg_gf_guard;
/
SHOW ERRORS PACKAGE pkg_gf_guard


PROMPT Running 05_pkg_gf_guard_body.sql
CREATE OR REPLACE PACKAGE BODY pkg_gf_guard AS
    g_test_date DATE;

    PROCEDURE require_owner IS
    BEGIN
        IF SYS_CONTEXT('USERENV','SESSION_USER') <> 'CREDO_ADMIN' THEN
            RAISE_APPLICATION_ERROR(-20102,'Only the schema owner can simulate dates.');
        END IF;
    END;

    PROCEDURE set_test_date(p_date IN DATE) IS
    BEGIN
        require_owner;
        IF p_date IS NULL THEN
            RAISE_APPLICATION_ERROR(-20103,'Use clear_test_date to restore the real date.');
        END IF;
        g_test_date := TRUNC(p_date);
    END;

    PROCEDURE clear_test_date IS
    BEGIN
        require_owner;
        g_test_date := NULL;
    END;

    FUNCTION effective_date RETURN DATE IS
        v_today DATE;
    BEGIN
        IF g_test_date IS NOT NULL THEN RETURN g_test_date; END IF;
        SELECT TRUNC(CAST(SYSTIMESTAMP AT TIME ZONE '+02:00' AS DATE)) INTO v_today FROM dual;
        RETURN v_today;
    END;

    -- Autonomous transaction commits the audit only, not business DML.
    PROCEDURE write_audit(p_table IN VARCHAR2,p_operation IN VARCHAR2,
                         p_date IN DATE,p_result IN VARCHAR2,p_reason IN VARCHAR2,
                         p_audit_id OUT NUMBER) IS
        PRAGMA AUTONOMOUS_TRANSACTION;
        v_test CHAR(1) := 'N';
    BEGIN
        IF g_test_date IS NOT NULL THEN v_test := 'Y'; END IF;
        INSERT INTO gf_audit_log(attempt_user,attempt_time,effective_date,table_name,
                 operation,result,reason,test_mode,session_id)
        VALUES(SYS_CONTEXT('USERENV','SESSION_USER'),SYSTIMESTAMP,p_date,p_table,
                 p_operation,p_result,p_reason,v_test,SYS_CONTEXT('USERENV','SESSIONID'))
        RETURNING audit_id INTO p_audit_id;
        COMMIT;
    EXCEPTION WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
    END;

    PROCEDURE check_and_log(p_table IN VARCHAR2,p_operation IN VARCHAR2,p_audit_id OUT NUMBER) IS
        v_date DATE := effective_date;
        v_reason VARCHAR2(250);
    BEGIN
        v_reason := fn_gf_block_reason(v_date);
        IF v_reason IS NOT NULL THEN
            write_audit(p_table,p_operation,v_date,'DENIED',v_reason,p_audit_id);
            RAISE_APPLICATION_ERROR(-20101,'GarageFlow: '||p_operation||' denied on '||
                p_table||'. '||v_reason||'. Changes allowed only on non-holiday weekends.');
        END IF;
        write_audit(p_table,p_operation,v_date,'ALLOWED','Non-holiday weekend',p_audit_id);
    END;

    PROCEDURE finish_audit(p_audit_id IN NUMBER,p_rows IN NUMBER) IS
        PRAGMA AUTONOMOUS_TRANSACTION;
    BEGIN
        UPDATE gf_audit_log SET rows_affected=p_rows WHERE audit_id=p_audit_id;
        COMMIT;
    EXCEPTION WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
    END;
END pkg_gf_guard;
/
SHOW ERRORS PACKAGE BODY pkg_gf_guard


PROMPT Running 06_simple_triggers.sql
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


PROMPT Running 07_compound_trigger.sql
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


PROMPT Running 08_fn_gf_fault_matches.sql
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


PROMPT Running 09_verify_objects.sql
SET SERVEROUTPUT ON
SHOW USER
SHOW CON_NAME
SELECT object_name,object_type,status FROM user_objects
WHERE object_name IN ('FN_GF_BLOCK_REASON','FN_GF_FAULT_MATCHES','PKG_GF_GUARD','TRG_GF_VEHICLE_MODEL_GUARD','TRG_GF_VEHICLE_GUARD','TRG_GF_FAULT_TYPE_GUARD','TRG_GF_TOOL_GUARD','TRG_GF_FAULT_TYPE_TOOL_GUARD','TRG_GF_FAULT_EVENT_GUARD') ORDER BY object_type,object_name;
SELECT trigger_name,table_name,status FROM user_triggers
WHERE trigger_name IN ('FN_GF_BLOCK_REASON','FN_GF_FAULT_MATCHES','PKG_GF_GUARD','TRG_GF_VEHICLE_MODEL_GUARD','TRG_GF_VEHICLE_GUARD','TRG_GF_FAULT_TYPE_GUARD','TRG_GF_TOOL_GUARD','TRG_GF_FAULT_TYPE_TOOL_GUARD','TRG_GF_FAULT_EVENT_GUARD') ORDER BY table_name;
SELECT name,type,line,position,text FROM user_errors
WHERE name IN ('FN_GF_BLOCK_REASON','FN_GF_FAULT_MATCHES','PKG_GF_GUARD','TRG_GF_VEHICLE_MODEL_GUARD','TRG_GF_VEHICLE_GUARD','TRG_GF_FAULT_TYPE_GUARD','TRG_GF_TOOL_GUARD','TRG_GF_FAULT_TYPE_TOOL_GUARD','TRG_GF_FAULT_EVENT_GUARD') AND attribute='ERROR' ORDER BY name,sequence;
DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM user_objects
    WHERE object_name IN ('FN_GF_BLOCK_REASON','FN_GF_FAULT_MATCHES','PKG_GF_GUARD','TRG_GF_VEHICLE_MODEL_GUARD','TRG_GF_VEHICLE_GUARD','TRG_GF_FAULT_TYPE_GUARD','TRG_GF_TOOL_GUARD','TRG_GF_FAULT_TYPE_TOOL_GUARD','TRG_GF_FAULT_EVENT_GUARD') AND status='VALID';
    IF v_count<>10 THEN RAISE_APPLICATION_ERROR(-20104,'Expected 10 VALID objects.'); END IF;
    SELECT COUNT(*) INTO v_count FROM user_triggers
    WHERE trigger_name IN ('FN_GF_BLOCK_REASON','FN_GF_FAULT_MATCHES','PKG_GF_GUARD','TRG_GF_VEHICLE_MODEL_GUARD','TRG_GF_VEHICLE_GUARD','TRG_GF_FAULT_TYPE_GUARD','TRG_GF_TOOL_GUARD','TRG_GF_FAULT_TYPE_TOOL_GUARD','TRG_GF_FAULT_EVENT_GUARD') AND status='ENABLED';
    IF v_count<>6 THEN RAISE_APPLICATION_ERROR(-20104,'Expected six ENABLED triggers.'); END IF;
    DBMS_OUTPUT.PUT_LINE('INSTALLATION CHECK PASSED: 10 VALID objects, 6 ENABLED triggers.');
END;
/


SET DEFINE ON
WHENEVER SQLERROR CONTINUE
