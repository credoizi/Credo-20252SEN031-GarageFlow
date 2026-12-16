-- GarageFlow - Vehicle Repair Management System
-- Student: Bizimana Credo |  ID: 20252SEN031 | Group: I


SET SERVEROUTPUT ON SIZE UNLIMITED
SET AUTOCOMMIT OFF
SET DEFINE OFF
SHOW USER
SHOW CON_NAME

DECLARE
    v_suffix VARCHAR2(10) := SUBSTR(RAWTOHEX(SYS_GUID()),1,10);
    v_vehicle vehicle.vehicle_id%TYPE := 'GFV'||v_suffix;
    v_vehicle2 vehicle.vehicle_id%TYPE := 'GFW'||v_suffix;
    v_vehicle3 vehicle.vehicle_id%TYPE := 'GFX'||v_suffix;
    v_missing vehicle.vehicle_id%TYPE := 'GFZ'||v_suffix;
    v_event fault_event.event_id%TYPE := 'GFE'||v_suffix;
    v_event2 fault_event.event_id%TYPE := 'GFF'||v_suffix;
    v_event3 fault_event.event_id%TYPE := 'GFG'||v_suffix;
    v_missing_event fault_event.event_id%TYPE := 'GFH'||v_suffix;
    v_model vehicle.model_id%TYPE;
    v_owner vehicle.owner_type%TYPE;
    v_route vehicle.primary_route%TYPE;
    v_fault fault_type.fault_id%TYPE;
    v_name fault_type.fault_name%TYPE;
    v_saved_vehicle vehicle.vehicle_id%TYPE;
    v_saved_event fault_event.event_id%TYPE;
    v_text VARCHAR2(4000);
    v_n NUMBER;
    v_severity NUMBER;
    v_count NUMBER;
    v_sum NUMBER;
    v_expected_count NUMBER;
    v_expected_sum NUMBER;
    v_code NUMBER;
    v_pass NUMBER := 0;
    v_fail NUMBER := 0;

    PROCEDURE pr_check(p_test VARCHAR2, p_expected VARCHAR2,
                       p_actual VARCHAR2, p_ok BOOLEAN) IS
    BEGIN
        IF p_ok THEN
            v_pass := v_pass + 1;
            DBMS_OUTPUT.PUT_LINE(p_test||' | expected='||NVL(p_expected,'NULL')||
                ' | actual='||NVL(p_actual,'NULL')||' | PASS');
        ELSE
            v_fail := v_fail + 1;
            DBMS_OUTPUT.PUT_LINE(p_test||' | expected='||NVL(p_expected,'NULL')||
                ' | actual='||NVL(p_actual,'NULL')||' | FAIL');
        END IF;
    END;

    PROCEDURE pr_num(p_test VARCHAR2, p_expected NUMBER, p_actual NUMBER) IS
    BEGIN
        pr_check(p_test, TO_CHAR(p_expected), TO_CHAR(p_actual),
            (p_expected IS NULL AND p_actual IS NULL) OR p_expected = p_actual);
    END;

    PROCEDURE pr_text(p_test VARCHAR2, p_expected VARCHAR2, p_actual VARCHAR2) IS
    BEGIN
        pr_check(p_test,p_expected,p_actual,
            (p_expected IS NULL AND p_actual IS NULL) OR p_expected = p_actual);
    END;
BEGIN
    SAVEPOINT gf_business_tests;
    IF SYS_CONTEXT('USERENV','CON_NAME') <> 'I_20252SEN031_CREDO_GF_DB'
       OR USER <> 'CREDO_ADMIN' THEN
        RAISE_APPLICATION_ERROR(-20090,'Connect to the GarageFlow PDB as CREDO_ADMIN.');
    END IF;
    SELECT model_id, owner_type, primary_route
      INTO v_model, v_owner, v_route
      FROM vehicle WHERE ROWNUM = 1;
    SELECT fault_id, fault_name INTO v_fault, v_name
      FROM fault_type WHERE ROWNUM = 1;
    -- Ensure generated identifiers do not collide with existing source data.
    SELECT COUNT(*) INTO v_n FROM vehicle
     WHERE vehicle_id IN (v_vehicle,v_vehicle2,v_vehicle3,v_missing);
    IF v_n <> 0 THEN RAISE_APPLICATION_ERROR(-20091,'Test ID collision; rerun.'); END IF;
    SELECT COUNT(*) INTO v_n FROM fault_event
     WHERE event_id IN (v_event,v_event2,v_event3,v_missing_event);
    IF v_n <> 0 THEN RAISE_APPLICATION_ERROR(-20091,'Test ID collision; rerun.'); END IF;
    DBMS_OUTPUT.PUT_LINE('BUSINESS TESTS | disposable test records; rolled back at end');
    pr_num('F01 normal severity', 1, fn_valid_severity(3));
    pr_num('F01 lower boundary', 1, fn_valid_severity(1));
    pr_num('F01 upper boundary', 1, fn_valid_severity(5));
    pr_num('F01 invalid zero', 0, fn_valid_severity(0));
    pr_num('F01 invalid six', 0, fn_valid_severity(6));
    pr_num('F01 invalid fractional', 0, fn_valid_severity(2.5));
    pr_num('F01 invalid NULL', 0, fn_valid_severity(NULL));
    pr_text('F02 normal lookup', v_name, fn_fault_name(v_fault));
    pr_text('F02 padded ID', v_name, fn_fault_name(' '||v_fault||' '));

BEGIN
    v_text := fn_fault_name(NULL);
    pr_num('F02 invalid NULL', -20011, 0);
EXCEPTION WHEN OTHERS THEN
    v_code := SQLCODE;
    pr_num('F02 invalid NULL', -20011, v_code);
END;
    pr_register_vehicle(v_vehicle,v_model,v_owner,v_route,v_saved_vehicle);
    pr_text('P05 normal returned ID', v_vehicle, v_saved_vehicle);
    SELECT COUNT(*) INTO v_n FROM vehicle WHERE vehicle_id=v_vehicle;
    pr_num('P05 row inserted', 1, v_n);
    pr_register_vehicle(' '||v_vehicle2||' ',v_model,v_owner,v_route,v_saved_vehicle);
    pr_text('P05 padded ID edge', v_vehicle2, v_saved_vehicle);

BEGIN
    pr_register_vehicle(NULL,v_model,v_owner,v_route,v_saved_vehicle);
    pr_num('P05 invalid required', -20020, 0);
EXCEPTION WHEN OTHERS THEN
    v_code := SQLCODE;
    pr_num('P05 invalid required', -20020, v_code);
END;

BEGIN
    pr_register_vehicle(v_vehicle,v_model,v_owner,v_route,v_saved_vehicle);
    pr_num('P05 duplicate', -20022, 0);
EXCEPTION WHEN OTHERS THEN
    v_code := SQLCODE;
    pr_num('P05 duplicate', -20022, v_code);
END;
    pr_num('F03 no events edge', 0, fn_vehicle_fault_count(v_vehicle2));
    pr_num('F04 no events edge', NULL, fn_vehicle_avg_severity(v_vehicle2));

BEGIN
    v_n := fn_vehicle_fault_count(v_missing);
    pr_num('F03 unknown vehicle', -20012, 0);
EXCEPTION WHEN OTHERS THEN
    v_code := SQLCODE;
    pr_num('F03 unknown vehicle', -20012, v_code);
END;

BEGIN
    v_n := fn_vehicle_avg_severity(v_missing);
    pr_num('F04 unknown vehicle', -20012, 0);
EXCEPTION WHEN OTHERS THEN
    v_code := SQLCODE;
    pr_num('F04 unknown vehicle', -20012, v_code);
END;
    pr_record_fault(v_event,v_vehicle,v_fault,SYSDATE,1000,3,2,0,v_saved_event,85,100,900);
    pr_text('P06 normal returned ID', v_event, v_saved_event);
    SELECT COUNT(*) INTO v_n FROM fault_event WHERE event_id=v_event AND severity=3 AND temperature_celsius=85;
    pr_num('P06 normal row', 1, v_n);
    pr_record_fault(v_event2,v_vehicle,v_fault,SYSDATE,0,1,2,0,v_saved_event);
    pr_text('P06 boundary returned ID', v_event2, v_saved_event);
    SELECT COUNT(*) INTO v_n FROM fault_event WHERE event_id=v_event2 AND mileage_at_fault=0 AND severity=1 AND temperature_celsius IS NULL AND pressure_kpa IS NULL AND engine_rpm IS NULL;
    pr_num('P06 boundary zero mileage null sensors', 1, v_n);

BEGIN
    pr_record_fault(v_event3,v_vehicle,v_fault,SYSDATE,1000,6,2,0,v_saved_event);
    pr_num('P06 invalid severity', -20021, 0);
EXCEPTION WHEN OTHERS THEN
    v_code := SQLCODE;
    pr_num('P06 invalid severity', -20021, v_code);
END;

BEGIN
    pr_record_fault(v_event3,v_vehicle,v_fault,SYSDATE,-1,3,2,0,v_saved_event);
    pr_num('P06 invalid mileage', -20021, 0);
EXCEPTION WHEN OTHERS THEN
    v_code := SQLCODE;
    pr_num('P06 invalid mileage', -20021, v_code);
END;

BEGIN
    pr_record_fault(v_event3,v_missing,v_fault,SYSDATE,1000,3,2,0,v_saved_event);
    pr_num('P06 unknown vehicle', -20023, 0);
EXCEPTION WHEN OTHERS THEN
    v_code := SQLCODE;
    pr_num('P06 unknown vehicle', -20023, v_code);
END;

BEGIN
    pr_record_fault(v_event,v_vehicle,v_fault,SYSDATE,1000,3,2,0,v_saved_event);
    pr_num('P06 duplicate event', -20022, 0);
EXCEPTION WHEN OTHERS THEN
    v_code := SQLCODE;
    pr_num('P06 duplicate event', -20022, v_code);
END;
    pr_num('F03 normal two events', 2, fn_vehicle_fault_count(v_vehicle));
    pr_num('F04 normal average', 2, fn_vehicle_avg_severity(v_vehicle));
    v_severity := 4; pr_update_fault_severity(v_event,v_severity);
    pr_num('P07 normal old severity', 3, v_severity);
    SELECT severity INTO v_n FROM fault_event WHERE event_id=v_event;
    pr_num('P07 normal new severity', 4, v_n);
    v_severity := 5; pr_update_fault_severity(v_event2,v_severity);
    pr_num('P07 upper boundary old', 1, v_severity);
    SELECT severity INTO v_n FROM fault_event WHERE event_id=v_event2;
    pr_num('P07 upper boundary new', 5, v_n);
    v_severity := 0;

BEGIN
    pr_update_fault_severity(v_event,v_severity);
    pr_num('P07 invalid severity', -20021, 0);
EXCEPTION WHEN OTHERS THEN
    v_code := SQLCODE;
    pr_num('P07 invalid severity', -20021, v_code);
END;
    v_severity := 3;

BEGIN
    pr_update_fault_severity(v_missing_event,v_severity);
    pr_num('P07 unknown event', -20024, 0);
EXCEPTION WHEN OTHERS THEN
    v_code := SQLCODE;
    pr_num('P07 unknown event', -20024, v_code);
END;
    SELECT COUNT(*),NVL(SUM(severity),0) INTO v_expected_count,v_expected_sum FROM fault_event WHERE severity >= 3;
    pr_review_faults(3,v_count,v_sum,100);
    pr_num('P08 normal count', v_expected_count, v_count);
    pr_num('P08 normal sum', v_expected_sum, v_sum);
    SELECT COUNT(*),NVL(SUM(severity),0) INTO v_expected_count,v_expected_sum FROM fault_event WHERE severity >= 5;
    pr_review_faults(5,v_count,v_sum,1);
    pr_num('P08 edge batch 1 count', v_expected_count, v_count);
    pr_num('P08 edge batch 1 sum', v_expected_sum, v_sum);

BEGIN
    pr_review_faults(6,v_count,v_sum,100);
    pr_num('P08 invalid threshold', -20025, 0);
EXCEPTION WHEN OTHERS THEN
    v_code := SQLCODE;
    pr_num('P08 invalid threshold', -20025, v_code);
END;

BEGIN
    pr_review_faults(3,v_count,v_sum,0);
    pr_num('P08 invalid batch', -20025, 0);
EXCEPTION WHEN OTHERS THEN
    v_code := SQLCODE;
    pr_num('P08 invalid batch', -20025, v_code);
END;

BEGIN
    pkg_garageflow.pr_register_with_fault(NULL,v_model,v_owner,v_route,v_event3,v_fault,SYSDATE,0,1,1,0,v_saved_event);
    pr_num('PKG invalid private key', -20026, 0);
EXCEPTION WHEN OTHERS THEN
    v_code := SQLCODE;
    pr_num('PKG invalid private key', -20026, v_code);
END;

BEGIN
    pkg_garageflow.pr_register_with_fault(v_vehicle3,v_model,v_owner,v_route,v_event3,v_fault,SYSDATE,0,6,1,0,v_saved_event);
    pr_num('PKG invalid second insert', -20021, 0);
EXCEPTION WHEN OTHERS THEN
    v_code := SQLCODE;
    pr_num('PKG invalid second insert', -20021, v_code);
END;
    SELECT COUNT(*) INTO v_n FROM vehicle WHERE vehicle_id=v_vehicle3;
    pr_num('PKG failed insert rolled back', 0, v_n);
    pkg_garageflow.pr_register_with_fault(' '||v_vehicle3||' ',v_model,v_owner,v_route,v_event3,v_fault,SYSDATE,0,1,1,0,v_saved_event);
    pr_text('PKG normal returned event', v_event3, v_saved_event);
    SELECT COUNT(*) INTO v_n FROM fault_event WHERE event_id=v_event3 AND vehicle_id=v_vehicle3 AND severity=1 AND mileage_at_fault=0;
    pr_num('PKG edge and linked row', 1, v_n);

    ROLLBACK TO gf_business_tests;
    SELECT COUNT(*) INTO v_n FROM vehicle
     WHERE vehicle_id IN (v_vehicle,v_vehicle2,v_vehicle3);
    pr_num('Cleanup after rollback',0,v_n);
    DBMS_OUTPUT.PUT_LINE('TOTAL | PASS='||v_pass||' | FAIL='||v_fail);
    IF v_fail > 0 THEN
        RAISE_APPLICATION_ERROR(-20092,'One or more business tests failed.');
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO gf_business_tests;
        DBMS_OUTPUT.PUT_LINE('BUSINESS TESTS STOPPED: '||SQLERRM);
        RAISE;
END;
/
SET DEFINE ON
