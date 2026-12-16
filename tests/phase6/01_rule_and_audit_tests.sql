-- GarageFlow - Vehicle Repair Management System
-- Student: Bizimana Credo | Student ID: 20252SEN031 | Group: I
-- Course: INSY 8311 - Database Development with PL/SQL
-- Phase VI - Advanced Programming and Auditing | Oracle 21c

SET SERVEROUTPUT ON SIZE UNLIMITED
SET AUTOCOMMIT OFF
SHOW USER
SHOW CON_NAME
DECLARE
    v_suffix VARCHAR2(10) := SUBSTR(RAWTOHEX(SYS_GUID()),1,10);
    v_vehicle vehicle.vehicle_id%TYPE := 'GF6V'||v_suffix;
    v_holiday_vehicle vehicle.vehicle_id%TYPE := 'GF6H'||v_suffix;
    v_event1 fault_event.event_id%TYPE := 'GF6A'||v_suffix;
    v_event2 fault_event.event_id%TYPE := 'GF6B'||v_suffix;
    v_model vehicle.model_id%TYPE;
    v_owner vehicle.owner_type%TYPE;
    v_route vehicle.primary_route%TYPE;
    v_fault fault_type.fault_id%TYPE;
    v_before NUMBER;
    v_count NUMBER;
    v_code NUMBER;
    v_message VARCHAR2(4000);
    v_session VARCHAR2(64) := SYS_CONTEXT('USERENV','SESSIONID');

    PROCEDURE assert_equal(p_label VARCHAR2,p_expected NUMBER,p_actual NUMBER) IS
    BEGIN
        DBMS_OUTPUT.PUT_LINE(p_label||' | expected='||p_expected||' | actual='||p_actual);
        IF p_actual IS NULL OR p_actual<>p_expected THEN
            RAISE_APPLICATION_ERROR(-20105,'FAIL: '||p_label);
        END IF;
        DBMS_OUTPUT.PUT_LINE('PASS: '||p_label);
    END;

    PROCEDURE expect_denied(p_label VARCHAR2,p_sql VARCHAR2) IS
    BEGIN
        v_code := 0;
        v_message := 'No error';
        BEGIN
            -- Only fixed, developer-written statements, never user inputs.
            EXECUTE IMMEDIATE p_sql;
        EXCEPTION WHEN OTHERS THEN
            v_code := SQLCODE;
            v_message := SQLERRM;
        END;
        DBMS_OUTPUT.PUT_LINE(p_label||' | '||v_message);
        assert_equal(p_label,-20101,v_code);
    END;
BEGIN
    SAVEPOINT gf6_start;
    IF SYS_CONTEXT('USERENV','CON_NAME') <> 'I_20252SEN031_CREDO_GF_DB'
       OR SYS_CONTEXT('USERENV','SESSION_USER') <> 'CREDO_ADMIN' THEN
        RAISE_APPLICATION_ERROR(-20100,'Use the GarageFlow owner connection.');
    END IF;
    pkg_gf_guard.clear_test_date;
    SELECT NVL(MAX(audit_id),0) INTO v_before FROM gf_audit_log;
    SELECT model_id,owner_type,primary_route INTO v_model,v_owner,v_route
    FROM vehicle WHERE ROWNUM=1;
    SELECT fault_id INTO v_fault FROM fault_type WHERE ROWNUM=1;
    SELECT COUNT(*) INTO v_count FROM vehicle WHERE vehicle_id IN (v_vehicle,v_holiday_vehicle);
    assert_equal('No vehicle ID collision',0,v_count);
    SELECT COUNT(*) INTO v_count FROM fault_event WHERE event_id IN (v_event1,v_event2);
    assert_equal('No event ID collision',0,v_count);

    DBMS_OUTPUT.PUT_LINE('=== WEEKDAY TEST: 2027-01-05 (Tuesday) ===');
    pkg_gf_guard.set_test_date(DATE '2027-01-05');
    expect_denied('VEHICLE_MODEL INSERT', 'INSERT INTO vehicle_model(model_id) SELECT model_id FROM vehicle_model WHERE 1=0');

    expect_denied('VEHICLE_MODEL UPDATE', 'UPDATE vehicle_model SET model_id=model_id WHERE 1=0');

    expect_denied('VEHICLE_MODEL DELETE', 'DELETE FROM vehicle_model WHERE 1=0');

    expect_denied('VEHICLE INSERT', 'INSERT INTO vehicle(vehicle_id) SELECT vehicle_id FROM vehicle WHERE 1=0');

    expect_denied('VEHICLE UPDATE', 'UPDATE vehicle SET vehicle_id=vehicle_id WHERE 1=0');

    expect_denied('VEHICLE DELETE', 'DELETE FROM vehicle WHERE 1=0');

    expect_denied('FAULT_TYPE INSERT', 'INSERT INTO fault_type(fault_id) SELECT fault_id FROM fault_type WHERE 1=0');

    expect_denied('FAULT_TYPE UPDATE', 'UPDATE fault_type SET fault_id=fault_id WHERE 1=0');

    expect_denied('FAULT_TYPE DELETE', 'DELETE FROM fault_type WHERE 1=0');

    expect_denied('TOOL INSERT', 'INSERT INTO tool(tool_name) SELECT tool_name FROM tool WHERE 1=0');

    expect_denied('TOOL UPDATE', 'UPDATE tool SET tool_name=tool_name WHERE 1=0');

    expect_denied('TOOL DELETE', 'DELETE FROM tool WHERE 1=0');

    expect_denied('FAULT_TYPE_TOOL INSERT', 'INSERT INTO fault_type_tool(fault_id) SELECT fault_id FROM fault_type_tool WHERE 1=0');

    expect_denied('FAULT_TYPE_TOOL UPDATE', 'UPDATE fault_type_tool SET fault_id=fault_id WHERE 1=0');

    expect_denied('FAULT_TYPE_TOOL DELETE', 'DELETE FROM fault_type_tool WHERE 1=0');

    expect_denied('FAULT_EVENT INSERT', 'INSERT INTO fault_event(event_id) SELECT event_id FROM fault_event WHERE 1=0');

    expect_denied('FAULT_EVENT UPDATE', 'UPDATE fault_event SET event_id=event_id WHERE 1=0');

    expect_denied('FAULT_EVENT DELETE', 'DELETE FROM fault_event WHERE 1=0');

    DBMS_OUTPUT.PUT_LINE('=== WEEKEND TEST: 2027-01-09 (Saturday) ===');
    pkg_gf_guard.set_test_date(DATE '2027-01-09');
    INSERT INTO vehicle(vehicle_id,model_id,owner_type,primary_route)
    VALUES(v_vehicle,v_model,v_owner,v_route);
    SELECT COUNT(*) INTO v_count FROM vehicle WHERE vehicle_id=v_vehicle;
    assert_equal('Weekend INSERT allowed',1,v_count);

    -- Actual-row operations as well as the zero-row coverage tests above.
    DBMS_OUTPUT.PUT_LINE('=== WEEKDAY: actual vehicle INSERT, UPDATE, DELETE ===');
    pkg_gf_guard.set_test_date(DATE '2027-01-05');
    v_code:=0;
    BEGIN
        INSERT INTO vehicle(vehicle_id,model_id,owner_type,primary_route)
        VALUES(v_holiday_vehicle,v_model,v_owner,v_route);
    EXCEPTION WHEN OTHERS THEN v_code:=SQLCODE; DBMS_OUTPUT.PUT_LINE(SQLERRM);
    END;
    assert_equal('Weekday real INSERT denied',-20101,v_code);
    v_code:=0;
    BEGIN
        UPDATE vehicle SET owner_type=owner_type WHERE vehicle_id=v_vehicle;
    EXCEPTION WHEN OTHERS THEN v_code:=SQLCODE; DBMS_OUTPUT.PUT_LINE(SQLERRM);
    END;
    assert_equal('Weekday real UPDATE denied',-20101,v_code);
    v_code:=0;
    BEGIN
        DELETE FROM vehicle WHERE vehicle_id=v_vehicle;
    EXCEPTION WHEN OTHERS THEN v_code:=SQLCODE; DBMS_OUTPUT.PUT_LINE(SQLERRM);
    END;
    assert_equal('Weekday real DELETE denied',-20101,v_code);
    SELECT COUNT(*) INTO v_count FROM vehicle WHERE vehicle_id=v_vehicle;
    assert_equal('Existing test vehicle remains',1,v_count);
    pkg_gf_guard.set_test_date(DATE '2027-01-09');
    DBMS_OUTPUT.PUT_LINE('=== WEEKEND: compound trigger ===');

    INSERT INTO fault_event(event_id,vehicle_id,fault_id,occurrence_date,
        mileage_at_fault,severity,difficulty,is_compound)
    VALUES(v_event1,v_vehicle,v_fault,DATE '2027-01-09',100,2,2,0);
    INSERT INTO fault_event(event_id,vehicle_id,fault_id,occurrence_date,
        mileage_at_fault,severity,difficulty,is_compound)
    VALUES(v_event2,v_vehicle,v_fault,DATE '2027-01-09',200,2,2,0);
    UPDATE fault_event SET severity=3 WHERE event_id IN (v_event1,v_event2);
    assert_equal('Compound UPDATE rows',2,SQL%ROWCOUNT);
    SELECT COUNT(*) INTO v_count FROM gf_audit_log
    WHERE audit_id>v_before AND session_id=v_session AND table_name='FAULT_EVENT'
      AND operation='UPDATE' AND result='ALLOWED' AND rows_affected=2;
    assert_equal('One audit row for two-row UPDATE',1,v_count);

    DBMS_OUTPUT.PUT_LINE('=== HOLIDAY TEST: 2027-01-02 (Saturday, public holiday) ===');
    pkg_gf_guard.set_test_date(DATE '2027-01-02');
    v_code:=0;
    BEGIN
        INSERT INTO vehicle(vehicle_id,model_id,owner_type,primary_route)
        VALUES(v_holiday_vehicle,v_model,v_owner,v_route);
    EXCEPTION WHEN OTHERS THEN
        v_code:=SQLCODE;
        DBMS_OUTPUT.PUT_LINE(SQLERRM);
    END;
    assert_equal('Holiday INSERT denied',-20101,v_code);
    SELECT COUNT(*) INTO v_count FROM vehicle WHERE vehicle_id=v_holiday_vehicle;
    assert_equal('Denied row absent',0,v_count);

    ROLLBACK TO gf6_start;
    pkg_gf_guard.clear_test_date;
    SELECT COUNT(*) INTO v_count FROM vehicle WHERE vehicle_id=v_vehicle;
    assert_equal('Test data removed by rollback',0,v_count);
    SELECT COUNT(*) INTO v_count FROM gf_audit_log
    WHERE audit_id>v_before AND session_id=v_session AND test_mode='Y'
      AND attempt_user='CREDO_ADMIN' AND result='DENIED';
    assert_equal('Denied audit entries survived rollback',22,v_count);
    SELECT COUNT(*) INTO v_count FROM gf_audit_log
    WHERE audit_id>v_before AND session_id=v_session AND test_mode='Y'
      AND attempt_user='CREDO_ADMIN' AND result='ALLOWED';
    assert_equal('Allowed audit entries survived rollback',4,v_count);
    DBMS_OUTPUT.PUT_LINE('ALL RULE AND AUDIT TESTS PASSED; test date cleared.');
EXCEPTION WHEN OTHERS THEN
    ROLLBACK TO gf6_start;
    IF SYS_CONTEXT('USERENV','SESSION_USER')='CREDO_ADMIN' THEN
        pkg_gf_guard.clear_test_date;
    END IF;
    RAISE;
END;
/
