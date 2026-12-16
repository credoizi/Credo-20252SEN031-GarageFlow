-- GarageFlow - Vehicle Repair Management System
-- Student: Bizimana Credo | ID: 20252SEN031 | Group: I

CREATE OR REPLACE PACKAGE BODY pkg_garageflow AS

    -- Private helper: inaccessible to callers outside this package.
    FUNCTION fn_clean_key(p_key IN VARCHAR2, p_label IN VARCHAR2)
        RETURN VARCHAR2
    IS
        e_empty_key EXCEPTION;
    BEGIN
        IF TRIM(p_key) IS NULL THEN RAISE e_empty_key; END IF;
        RETURN TRIM(p_key);
    EXCEPTION
        WHEN e_empty_key THEN
            RAISE_APPLICATION_ERROR(-20026,p_label||' must not be blank.');
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(-20029,'ID validation failed: '||SUBSTR(SQLERRM,1,400));
    END fn_clean_key;

    -- Both inserts must succeed together; caller owns COMMIT.
    PROCEDURE pr_register_with_fault (
    p_vehicle_id IN vehicle.vehicle_id%TYPE,
    p_model_id IN vehicle.model_id%TYPE,
    p_owner_type IN vehicle.owner_type%TYPE,
    p_primary_route IN vehicle.primary_route%TYPE,
    p_event_id IN fault_event.event_id%TYPE,
    p_fault_id IN fault_event.fault_id%TYPE,
    p_occurrence_date IN fault_event.occurrence_date%TYPE,
    p_mileage IN fault_event.mileage_at_fault%TYPE,
    p_severity IN fault_event.severity%TYPE,
    p_difficulty IN fault_event.difficulty%TYPE,
    p_is_compound IN fault_event.is_compound%TYPE,
    p_saved_event_id OUT fault_event.event_id%TYPE
    )
    IS
        v_vehicle_id vehicle.vehicle_id%TYPE;
        v_event_id fault_event.event_id%TYPE;
        v_saved_vehicle vehicle.vehicle_id%TYPE;
        v_error_code NUMBER;
        v_error_message VARCHAR2(4000);
    BEGIN
        SAVEPOINT gf_registration;
        v_vehicle_id := fn_clean_key(p_vehicle_id, 'Vehicle ID');
        v_event_id := fn_clean_key(p_event_id, 'Event ID');

        pr_register_vehicle(v_vehicle_id, p_model_id, p_owner_type,
                            p_primary_route, v_saved_vehicle);
        pr_record_fault(v_event_id, v_saved_vehicle, p_fault_id,
                        p_occurrence_date, p_mileage, p_severity,
                        p_difficulty, p_is_compound, p_saved_event_id);
    EXCEPTION
        WHEN OTHERS THEN
            v_error_code := SQLCODE;
            v_error_message := SQLERRM;
            ROLLBACK TO gf_registration;
            IF v_error_code BETWEEN -20999 AND -20000 THEN
                RAISE;
            ELSE
                RAISE_APPLICATION_ERROR(-20029,'Registration workflow failed: '||SUBSTR(v_error_message,1,400));
            END IF;
    END pr_register_with_fault;

END pkg_garageflow;
/
SHOW ERRORS PACKAGE BODY pkg_garageflow
