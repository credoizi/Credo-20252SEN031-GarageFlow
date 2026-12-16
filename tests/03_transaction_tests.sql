-- GarageFlow - Vehicle Repair Management System
-- Student: Bizimana Credo |  ID: 20252SEN031 | Group: I


SET SERVEROUTPUT ON SIZE UNLIMITED
SET AUTOCOMMIT OFF
SHOW USER
SHOW CON_NAME

DECLARE
    v_suffix VARCHAR2(10) := SUBSTR(RAWTOHEX(SYS_GUID()),1,10);
    v_vehicle vehicle.vehicle_id%TYPE := 'GFT'||v_suffix;
    v_marker vehicle.vehicle_id%TYPE := 'GFM'||v_suffix;
    v_event fault_event.event_id%TYPE := 'GFT'||v_suffix;
    v_model vehicle.model_id%TYPE;
    v_owner vehicle.owner_type%TYPE;
    v_route vehicle.primary_route%TYPE;
    v_fault fault_type.fault_id%TYPE;
    v_saved_vehicle vehicle.vehicle_id%TYPE;
    v_saved_event fault_event.event_id%TYPE;
    v_count NUMBER;
    v_code NUMBER := 0;
    v_committed BOOLEAN := FALSE;
    v_pass NUMBER := 0;

    PROCEDURE pr_check(p_test VARCHAR2,p_expected NUMBER,p_actual NUMBER) IS
    BEGIN
        IF p_expected <> p_actual OR p_actual IS NULL THEN
            DBMS_OUTPUT.PUT_LINE(p_test||' | expected='||p_expected||
                ' | actual='||NVL(TO_CHAR(p_actual),'NULL')||' | FAIL');
            RAISE_APPLICATION_ERROR(-20093,'Transaction check failed.');
        END IF;
        v_pass := v_pass+1;
        DBMS_OUTPUT.PUT_LINE(p_test||' | expected='||p_expected||
            ' | actual='||p_actual||' | PASS');
    END;

    PROCEDURE pr_create(p_severity NUMBER) IS
    BEGIN
        pkg_garageflow.pr_register_with_fault(
            v_vehicle,v_model,v_owner,v_route,v_event,v_fault,
            SYSDATE,0,p_severity,1,0,v_saved_event);
    END;
BEGIN
    IF SYS_CONTEXT('USERENV','CON_NAME') <> 'I_20252SEN031_CREDO_GF_DB'
       OR USER <> 'CREDO_ADMIN' THEN
        RAISE_APPLICATION_ERROR(-20090,'Connect to the GarageFlow PDB as CREDO_ADMIN.');
    END IF;
    SELECT model_id,owner_type,primary_route INTO v_model,v_owner,v_route
    FROM vehicle WHERE ROWNUM=1;
    SELECT fault_id INTO v_fault FROM fault_type WHERE ROWNUM=1;
    SELECT COUNT(*) INTO v_count FROM vehicle
      WHERE vehicle_id IN (v_vehicle,v_marker);
    IF v_count <> 0 THEN RAISE_APPLICATION_ERROR(-20091,'Test ID collision.'); END IF;
    SELECT COUNT(*) INTO v_count FROM fault_event WHERE event_id=v_event;
    IF v_count <> 0 THEN RAISE_APPLICATION_ERROR(-20091,'Test ID collision.'); END IF;
    DBMS_OUTPUT.PUT_LINE('Transaction test IDs: vehicle='||v_vehicle||
        ' | event='||v_event||' | marker='||v_marker);

    -- Earlier caller work must survive rollback of a failed package call.
    SAVEPOINT gf_transaction_start;
    pr_register_vehicle(v_marker,v_model,v_owner,v_route,v_saved_vehicle);
    BEGIN
        pr_create(6);
    EXCEPTION WHEN OTHERS THEN v_code := SQLCODE;
    END;
    pr_check('T01 second insert rejected',-20021,v_code);
    SELECT COUNT(*) INTO v_count FROM vehicle WHERE vehicle_id=v_vehicle;
    pr_check('T02 failed vehicle absent',0,v_count);
    SELECT COUNT(*) INTO v_count FROM fault_event WHERE event_id=v_event;
    pr_check('T03 failed event absent',0,v_count);
    SELECT COUNT(*) INTO v_count FROM vehicle WHERE vehicle_id=v_marker;
    pr_check('T04 earlier caller work preserved',1,v_count);
    ROLLBACK TO gf_transaction_start;
    SELECT COUNT(*) INTO v_count FROM vehicle WHERE vehicle_id=v_marker;
    pr_check('T05 marker rolled back',0,v_count);

    -- A successful workflow remains under caller control.
    SAVEPOINT gf_caller_save;
    pr_create(3);
    SELECT COUNT(*) INTO v_count FROM fault_event WHERE event_id=v_event;
    pr_check('T06 successful event before rollback',1,v_count);
    ROLLBACK TO gf_caller_save;
    SELECT COUNT(*) INTO v_count FROM fault_event WHERE event_id=v_event;
    pr_check('T07 caller rollback event absent',0,v_count);
    SELECT COUNT(*) INTO v_count FROM vehicle WHERE vehicle_id=v_vehicle;
    pr_check('T08 caller rollback vehicle absent',0,v_count);

    -- COMMIT proof; cleanup after verification.
    pr_create(3);
    COMMIT;
    v_committed := TRUE;
    SELECT COUNT(*) INTO v_count FROM fault_event WHERE event_id=v_event;
    pr_check('T09 committed event exists',1,v_count);
    SELECT COUNT(*) INTO v_count FROM vehicle WHERE vehicle_id=v_vehicle;
    pr_check('T10 committed vehicle exists',1,v_count);
    DELETE FROM fault_event WHERE event_id=v_event AND vehicle_id=v_vehicle;
    DELETE FROM vehicle WHERE vehicle_id=v_vehicle;
    COMMIT;
    v_committed := FALSE;
    SELECT COUNT(*) INTO v_count FROM fault_event WHERE event_id=v_event;
    pr_check('T11 event cleanup complete',0,v_count);
    SELECT COUNT(*) INTO v_count FROM vehicle WHERE vehicle_id=v_vehicle;
    pr_check('T12 vehicle cleanup complete',0,v_count);
    DBMS_OUTPUT.PUT_LINE('TRANSACTION TESTS | PASS='||v_pass||' | FAIL=0');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        IF v_committed THEN
            DELETE FROM fault_event WHERE event_id=v_event AND vehicle_id=v_vehicle;
            DELETE FROM vehicle WHERE vehicle_id=v_vehicle;
            COMMIT;
        END IF;
        DBMS_OUTPUT.PUT_LINE('TRANSACTION TEST STOPPED: '||SQLERRM);
        RAISE;
END;
/
