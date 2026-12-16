-- GarageFlow - Vehicle Repair Management System
-- Student: Bizimana Credo | Student ID: 20252SEN031 | Group: I
-- Owner-only, controlled test dates. Run in a fresh CREDO_ADMIN worksheet.
SET SERVEROUTPUT ON SIZE UNLIMITED
SET AUTOCOMMIT OFF
SHOW USER
SHOW CON_NAME
DECLARE
  v_event fault_event.event_id%TYPE;
  v_vehicle fault_event.vehicle_id%TYPE;
  v_original fault_event.severity%TYPE;
  v_new fault_event.severity%TYPE;
  v_observed fault_event.severity%TYPE;
  v_code NUMBER;
BEGIN
  IF SYS_CONTEXT('USERENV','SESSION_USER') <> 'CREDO_ADMIN'
     OR SYS_CONTEXT('USERENV','CON_NAME') <> 'I_20252SEN031_CREDO_GF_DB' THEN
    RAISE_APPLICATION_ERROR(-20100,'Connect to GarageFlow as CREDO_ADMIN.');
  END IF;
  SELECT event_id,vehicle_id,severity INTO v_event,v_vehicle,v_original
  FROM fault_event WHERE event_id=(SELECT MIN(event_id) FROM fault_event);
  DBMS_OUTPUT.PUT_LINE('Function: vehicle '||v_vehicle||' faults = '||
       fn_vehicle_fault_count(v_vehicle));
  DBMS_OUTPUT.PUT_LINE('Actual event '||v_event||', original severity='||v_original);

  SAVEPOINT demo_start;
  pkg_gf_guard.set_test_date(DATE '2027-01-09');
  v_new:=CASE WHEN v_original=5 THEN 4 ELSE v_original+1 END;
  pr_update_fault_severity(v_event,v_new);
  SELECT severity INTO v_observed FROM fault_event WHERE event_id=v_event;
  DBMS_OUTPUT.PUT_LINE('Simulated weekend procedure: old='||v_new||', new='||v_observed);
  IF v_new<>v_original OR v_observed=v_original THEN
    RAISE_APPLICATION_ERROR(-20106,'Unexpected procedure result.');
  END IF;
  ROLLBACK TO demo_start;
  pkg_gf_guard.set_test_date(DATE '2027-01-05');
  v_new:=CASE WHEN v_original=5 THEN 4 ELSE v_original+1 END;
  v_code:=0;
  BEGIN
    UPDATE fault_event SET severity=v_new WHERE event_id=v_event;
  EXCEPTION WHEN OTHERS THEN
    v_code:=SQLCODE; DBMS_OUTPUT.PUT_LINE(SQLERRM);
  END;
  IF v_code<>-20101 THEN
    RAISE_APPLICATION_ERROR(-20106,'Expected ORA-20101 for simulated weekday.');
  END IF;
  ROLLBACK TO demo_start;
  pkg_gf_guard.clear_test_date;
  SELECT severity INTO v_observed FROM fault_event WHERE event_id=v_event;
  IF v_observed<>v_original THEN
    RAISE_APPLICATION_ERROR(-20106,'Rollback verification failed.');
  END IF;
  DBMS_OUTPUT.PUT_LINE('Business data unchanged; audit records retained.');
EXCEPTION WHEN OTHERS THEN
  ROLLBACK;
  IF SYS_CONTEXT('USERENV','SESSION_USER')='CREDO_ADMIN' THEN
    pkg_gf_guard.clear_test_date;
  END IF;
  RAISE;
END;
/
SELECT audit_id,attempt_user,attempt_time,table_name,operation,result,reason,rows_affected,test_mode
FROM gf_audit_log
WHERE session_id=SYS_CONTEXT('USERENV','SESSIONID')
ORDER BY audit_id DESC FETCH FIRST 10 ROWS ONLY;
