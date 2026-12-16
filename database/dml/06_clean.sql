
/*
    Student Name : Bizimana Credo
    ID   : 20252SEN031
    Group        : I
    Project      : GARAGEFLOW - VEHICLE REPAIR MANAGEMENT SYSTEM
*/

-- 1. Count records before cleaning
SELECT COUNT(*) AS records_before_cleaning
FROM stg_fault_events;


-- 2. Remove unnecessary spaces from important text columns
UPDATE stg_fault_events
SET
    event_id       = TRIM(event_id),
    vehicle_id     = TRIM(vehicle_id),
    model_id       = TRIM(model_id),
    vehicle_type   = TRIM(vehicle_type),
    fuel_type      = TRIM(fuel_type),
    fault_code     = TRIM(fault_code),
    fault_system   = TRIM(fault_system),
    fault_category = TRIM(fault_category),
    fault_name     = TRIM(fault_name),
    occurrence_date = TRIM(occurrence_date),
    typical_season = TRIM(typical_season),
    owner_type     = TRIM(owner_type),
    primary_route  = TRIM(primary_route);

COMMIT;


-- 3. Standardize text values
UPDATE stg_fault_events
SET
    vehicle_type   = INITCAP(LOWER(vehicle_type)),
    fuel_type      = INITCAP(LOWER(fuel_type)),
    fault_system   = INITCAP(LOWER(fault_system)),
    fault_category = INITCAP(LOWER(fault_category)),
    fault_name     = INITCAP(LOWER(fault_name)),
    typical_season = INITCAP(LOWER(typical_season)),
    owner_type     = INITCAP(LOWER(owner_type));

COMMIT;


-- 4. Identify duplicate event records
SELECT
    event_id,
    COUNT(*) AS duplicate_count
FROM stg_fault_events
GROUP BY event_id
HAVING COUNT(*) > 1;


-- 5. Remove duplicate records using event_id
DELETE FROM stg_fault_events s
WHERE s.ROWID NOT IN (
    SELECT MIN(x.ROWID)
    FROM stg_fault_events x
    GROUP BY x.event_id
);

COMMIT;


-- 6. Identify records with missing important values
SELECT COUNT(*) AS missing_required_values
FROM stg_fault_events
WHERE event_id IS NULL
   OR vehicle_id IS NULL
   OR model_id IS NULL
   OR fault_code IS NULL
   OR occurrence_date IS NULL
   OR mileage_at_fault IS NULL
   OR severity IS NULL
   OR difficulty IS NULL
   OR is_compound IS NULL;


-- 7. Identify invalid dates
SELECT event_id, occurrence_date
FROM stg_fault_events
WHERE VALIDATE_CONVERSION(
    occurrence_date AS DATE,
    'YYYY-MM-DD'
) = 0;


-- 8. Identify invalid numeric values
SELECT event_id, mileage_at_fault, severity, difficulty,
       is_compound
FROM stg_fault_events
WHERE VALIDATE_CONVERSION(mileage_at_fault AS NUMBER) = 0
   OR VALIDATE_CONVERSION(severity AS NUMBER) = 0
   OR VALIDATE_CONVERSION(difficulty AS NUMBER) = 0
   OR VALIDATE_CONVERSION(is_compound AS NUMBER) = 0;


-- 9. Count records after cleaning
SELECT COUNT(*) AS records_after_cleaning
FROM stg_fault_events;


-- 10. Check distinct vehicles, models and fault types
SELECT
    COUNT(DISTINCT vehicle_id) AS total_vehicles,
    COUNT(DISTINCT model_id) AS total_models,
    COUNT(DISTINCT fault_code) AS total_fault_types
FROM stg_fault_events;
