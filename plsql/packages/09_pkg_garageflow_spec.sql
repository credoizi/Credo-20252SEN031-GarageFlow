-- GarageFlow - Vehicle Repair Management System
-- Student: Bizimana Credo | ID: 20252SEN031 | Group: I

CREATE OR REPLACE PACKAGE pkg_garageflow AS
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
    );
END pkg_garageflow;
/
SHOW ERRORS PACKAGE pkg_garageflow
