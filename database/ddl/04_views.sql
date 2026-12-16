
/*
    Student Name : Bizimana Credo
    ID   : 20252SEN031
    Group        : I
    Project      : GARAGEFLOW - VEHICLE REPAIR MANAGEMENT SYSTEM
*/

-- 1. Reporting view: vehicle fault details
CREATE OR REPLACE VIEW vw_vehicle_fault_report AS
SELECT
    fe.event_id,
    fe.vehicle_id,
    vm.vehicle_type,
    vm.fuel_type,
    fe.fault_id,
    ft.fault_name,
    ft.fault_system,
    ft.fault_category,
    fe.occurrence_date,
    fe.mileage_at_fault,
    fe.severity,
    fe.difficulty
FROM fault_event fe
JOIN vehicle v
    ON fe.vehicle_id = v.vehicle_id
JOIN vehicle_model vm
    ON v.model_id = vm.model_id
JOIN fault_type ft
    ON fe.fault_id = ft.fault_id;


-- 2. Summary view: number of fault events per fault type
CREATE OR REPLACE VIEW vw_fault_summary AS
SELECT
    ft.fault_id,
    ft.fault_name,
    ft.fault_system,
    COUNT(fe.event_id) AS total_fault_events,
    ROUND(AVG(fe.severity), 2) AS average_severity
FROM fault_type ft
LEFT JOIN fault_event fe
    ON ft.fault_id = fe.fault_id
GROUP BY
    ft.fault_id,
    ft.fault_name,
    ft.fault_system;


-- 3. Protected view: read-only vehicle information
CREATE OR REPLACE VIEW vw_vehicle_readonly AS
SELECT
    vehicle_id,
    model_id,
    owner_type,
    primary_route
FROM vehicle
WITH READ ONLY;


-- 4. Test reporting view
SELECT *
FROM vw_vehicle_fault_report
FETCH FIRST 10 ROWS ONLY;


-- 5. Test summary view
SELECT *
FROM vw_fault_summary
ORDER BY total_fault_events DESC;


-- 6. Test protected view
SELECT *
FROM vw_vehicle_readonly
FETCH FIRST 10 ROWS ONLY;


-- 7. Verify created views
SELECT
    view_name,
    text_length
FROM user_views
WHERE view_name IN (
    'VW_VEHICLE_FAULT_REPORT',
    'VW_FAULT_SUMMARY',
    'VW_VEHICLE_READONLY'
)
ORDER BY view_name;
