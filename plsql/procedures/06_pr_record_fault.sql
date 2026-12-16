-- GarageFlow - Vehicle Repair Management System
-- Student: Bizimana Credo | ID: 20252SEN031 | Group: I

CREATE OR REPLACE PROCEDURE pr_record_fault (
    p_event_id IN fault_event.event_id%TYPE,
    p_vehicle_id IN fault_event.vehicle_id%TYPE,
    p_fault_id IN fault_event.fault_id%TYPE,
    p_occurrence_date IN fault_event.occurrence_date%TYPE,
    p_mileage IN fault_event.mileage_at_fault%TYPE,
    p_severity IN fault_event.severity%TYPE,
    p_difficulty IN fault_event.difficulty%TYPE,
    p_is_compound IN fault_event.is_compound%TYPE,
    p_saved_event_id OUT fault_event.event_id%TYPE,
    p_temperature IN fault_event.temperature_celsius%TYPE DEFAULT NULL,
    p_pressure IN fault_event.pressure_kpa%TYPE DEFAULT NULL,
    p_rpm IN fault_event.engine_rpm%TYPE DEFAULT NULL
)
IS
    e_invalid_input EXCEPTION;
    e_parent_missing EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_parent_missing, -2291);
BEGIN
    IF TRIM(p_event_id) IS NULL OR TRIM(p_vehicle_id) IS NULL
       OR TRIM(p_fault_id) IS NULL OR p_occurrence_date IS NULL
       OR p_mileage IS NULL OR p_mileage < 0 OR p_mileage <> TRUNC(p_mileage)
       OR fn_valid_severity(p_severity) = 0
       OR fn_valid_severity(p_difficulty) = 0
       OR p_is_compound IS NULL OR p_is_compound NOT IN (0,1) THEN
        RAISE e_invalid_input;
    END IF;
    INSERT INTO fault_event(
        event_id, vehicle_id, fault_id, occurrence_date, mileage_at_fault,
        severity, difficulty, is_compound, temperature_celsius, pressure_kpa, engine_rpm)
    VALUES(
        TRIM(p_event_id), TRIM(p_vehicle_id), TRIM(p_fault_id),
        p_occurrence_date, p_mileage, p_severity, p_difficulty, p_is_compound,
        p_temperature, p_pressure, p_rpm)
    RETURNING event_id INTO p_saved_event_id;
EXCEPTION
    WHEN e_invalid_input THEN
        RAISE_APPLICATION_ERROR(-20021,
            'Required IDs/date, non-negative integer mileage, severity/difficulty 1-5 and flag 0/1 are required.');
    WHEN DUP_VAL_ON_INDEX THEN
        RAISE_APPLICATION_ERROR(-20022,'Event ID already exists.');
    WHEN e_parent_missing THEN
        RAISE_APPLICATION_ERROR(-20023,'Vehicle or fault ID does not exist.');
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20029,'Fault registration failed: '||SUBSTR(SQLERRM,1,400));
END;
/
SHOW ERRORS PROCEDURE pr_record_fault
