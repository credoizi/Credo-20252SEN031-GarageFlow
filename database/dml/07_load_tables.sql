
/*
    Student Name : Bizimana Credo
    ID           : 20252SEN031
    Group        : I
    Project      : GARAGEFLOW - VEHICLE REPAIR MANAGEMENT SYSTEM

    Purpose:
    Transfer cleaned staging data into the final tables.
    Parent tables are loaded before child tables.
*/

-- 1. Load VEHICLE_MODEL
INSERT INTO vehicle_model (
    model_id,
    vehicle_type,
    fuel_type
)
SELECT DISTINCT
    model_id,
    vehicle_type,
    fuel_type
FROM stg_fault_events
WHERE model_id IS NOT NULL;


-- 2. Load FAULT_TYPE
INSERT INTO fault_type (
    fault_id,
    fault_name,
    fault_system,
    fault_category,
    common_mileage,
    typical_season
)
SELECT DISTINCT
    fault_code,
    fault_name,
    fault_system,
    fault_category,
    TO_NUMBER(common_mileage),
    typical_season
FROM stg_fault_events
WHERE fault_code IS NOT NULL;


-- 3. Load TOOL
-- The CSV stores multiple tools separated by semicolons.
INSERT INTO tool (tool_name)
SELECT DISTINCT
    TRIM(REGEXP_SUBSTR(s.required_tool, '[^;]+', 1, n.lvl))
FROM stg_fault_events s
CROSS JOIN (
    SELECT LEVEL AS lvl
    FROM dual
    CONNECT BY LEVEL <= 30
) n
WHERE s.required_tool IS NOT NULL
  AND TRIM(REGEXP_SUBSTR(s.required_tool, '[^;]+', 1, n.lvl))
      IS NOT NULL
  AND NOT EXISTS (
      SELECT 1
      FROM tool t
      WHERE t.tool_name =
          TRIM(REGEXP_SUBSTR(s.required_tool, '[^;]+', 1, n.lvl))
  );


-- 4. Load VEHICLE
INSERT INTO vehicle (
    vehicle_id,
    model_id,
    owner_type,
    primary_route
)
SELECT DISTINCT
    s.vehicle_id,
    s.model_id,
    s.owner_type,
    s.primary_route
FROM stg_fault_events s
WHERE s.vehicle_id IS NOT NULL
  AND EXISTS (
      SELECT 1
      FROM vehicle_model vm
      WHERE vm.model_id = s.model_id
  );


-- 5. Load FAULT_EVENT
INSERT INTO fault_event (
    event_id,
    vehicle_id,
    fault_id,
    occurrence_date,
    mileage_at_fault,
    severity,
    difficulty,
    is_compound,
    temperature_celsius,
    pressure_kpa,
    engine_rpm
)
SELECT
    s.event_id,
    s.vehicle_id,
    s.fault_code,
    TO_DATE(s.occurrence_date, 'YYYY-MM-DD'),
    TO_NUMBER(s.mileage_at_fault),
    TO_NUMBER(s.severity),
    TO_NUMBER(s.difficulty),
    TO_NUMBER(s.is_compound),
    TO_NUMBER(NULLIF(s.temperature_celsius, '')),
    TO_NUMBER(NULLIF(s.pressure_kpa, '')),
    TO_NUMBER(NULLIF(s.engine_rpm, ''))
FROM stg_fault_events s
WHERE s.event_id IS NOT NULL
  AND EXISTS (
      SELECT 1
      FROM vehicle v
      WHERE v.vehicle_id = s.vehicle_id
  )
  AND EXISTS (
      SELECT 1
      FROM fault_type ft
      WHERE ft.fault_id = s.fault_code
  );


-- 6. Load FAULT_TYPE_TOOL
INSERT INTO fault_type_tool (
    fault_id,
    tool_id
)
SELECT DISTINCT
    ft.fault_id,
    t.tool_id
FROM stg_fault_events s
CROSS JOIN (
    SELECT LEVEL AS lvl
    FROM dual
    CONNECT BY LEVEL <= 30
) n
JOIN fault_type ft
    ON ft.fault_id = s.fault_code
JOIN tool t
    ON t.tool_name =
       TRIM(REGEXP_SUBSTR(s.required_tool, '[^;]+', 1, n.lvl))
WHERE s.required_tool IS NOT NULL
  AND TRIM(REGEXP_SUBSTR(s.required_tool, '[^;]+', 1, n.lvl))
      IS NOT NULL
  AND NOT EXISTS (
      SELECT 1
      FROM fault_type_tool existing
      WHERE existing.fault_id = ft.fault_id
        AND existing.tool_id = t.tool_id
  );


-- 7. Save all inserted records
COMMIT;


-- 8. Display record counts in all final tables
SELECT 'VEHICLE_MODEL' AS table_name, COUNT(*) AS total_records
FROM vehicle_model
UNION ALL
SELECT 'VEHICLE', COUNT(*) FROM vehicle
UNION ALL
SELECT 'FAULT_TYPE', COUNT(*) FROM fault_type
UNION ALL
SELECT 'FAULT_EVENT', COUNT(*) FROM fault_event
UNION ALL
SELECT 'TOOL', COUNT(*) FROM tool
UNION ALL
SELECT 'FAULT_TYPE_TOOL', COUNT(*) FROM fault_type_tool;

SELECT COUNT(*) AS staging_records
FROM stg_fault_events;

SELECT *
FROM stg_fault_events
FETCH FIRST 10 ROWS ONLY;

SELECT
    COUNT(event_id) AS events,
    COUNT(vehicle_id) AS vehicles,
    COUNT(model_id) AS models,
    COUNT(fault_code) AS fault_codes
FROM stg_fault_events;

SELECT 'VEHICLE_MODEL' AS table_name, COUNT(*) AS total_records
FROM vehicle_model
UNION ALL
SELECT 'VEHICLE', COUNT(*) FROM vehicle
UNION ALL
SELECT 'FAULT_TYPE', COUNT(*) FROM fault_type
UNION ALL
SELECT 'FAULT_EVENT', COUNT(*) FROM fault_event
UNION ALL
SELECT 'TOOL', COUNT(*) FROM tool
UNION ALL
SELECT 'FAULT_TYPE_TOOL', COUNT(*) FROM fault_type_tool;