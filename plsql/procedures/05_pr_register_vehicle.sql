-- GarageFlow - Vehicle Repair Management System
-- Student: Bizimana Credo | ID: 20252SEN031 | Group: I

CREATE OR REPLACE PROCEDURE pr_register_vehicle (
    p_vehicle_id   IN vehicle.vehicle_id%TYPE,
    p_model_id     IN vehicle.model_id%TYPE,
    p_owner_type   IN vehicle.owner_type%TYPE,
    p_primary_route IN vehicle.primary_route%TYPE,
    p_saved_vehicle_id OUT vehicle.vehicle_id%TYPE
)
IS
    e_invalid_input EXCEPTION;
    e_parent_missing EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_parent_missing, -2291);
BEGIN
    IF TRIM(p_vehicle_id) IS NULL OR TRIM(p_model_id) IS NULL
       OR TRIM(p_owner_type) IS NULL OR TRIM(p_primary_route) IS NULL THEN
        RAISE e_invalid_input;
    END IF;

    INSERT INTO vehicle(vehicle_id, model_id, owner_type, primary_route)
    VALUES (TRIM(p_vehicle_id), TRIM(p_model_id), TRIM(p_owner_type), TRIM(p_primary_route))
    RETURNING vehicle_id INTO p_saved_vehicle_id;
EXCEPTION
    WHEN e_invalid_input THEN
        RAISE_APPLICATION_ERROR(-20020,'Vehicle ID, model, owner and route are required.');
    WHEN DUP_VAL_ON_INDEX THEN
        RAISE_APPLICATION_ERROR(-20022,'Vehicle ID already exists.');
    WHEN e_parent_missing THEN
        RAISE_APPLICATION_ERROR(-20023,'Choose an existing vehicle model.');
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20029,'Vehicle registration failed: '||SUBSTR(SQLERRM,1,400));
END;
/
SHOW ERRORS PROCEDURE pr_register_vehicle
