-- GarageFlow - Vehicle Repair Management System
-- Student: Bizimana Credo | ID: 20252SEN031 | Group: I

CREATE OR REPLACE FUNCTION fn_vehicle_avg_severity (
    p_vehicle_id IN vehicle.vehicle_id%TYPE
) RETURN NUMBER
IS
    v_vehicle_id vehicle.vehicle_id%TYPE;
    v_result NUMBER;
    e_empty_key EXCEPTION;
BEGIN
    IF TRIM(p_vehicle_id) IS NULL THEN RAISE e_empty_key; END IF;
    SELECT vehicle_id INTO v_vehicle_id
    FROM vehicle WHERE vehicle_id = TRIM(p_vehicle_id);

    SELECT ROUND(AVG(severity), 2) INTO v_result
    FROM fault_event WHERE vehicle_id = v_vehicle_id;
    RETURN v_result;
EXCEPTION
    WHEN e_empty_key OR NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20012, 'Vehicle ID not found.');
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20019, 'Vehicle fault calculation failed: '||SUBSTR(SQLERRM,1,400));
END;
/
SHOW ERRORS FUNCTION fn_vehicle_avg_severity
