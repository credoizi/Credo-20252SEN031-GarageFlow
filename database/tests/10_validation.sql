
/*
    Student Name : Bizimana Credo
    ID           : 20252SEN031
    Group        : I
    Project      : GARAGEFLOW
*/

-- 1. Verify database connection
SHOW USER;
SHOW CON_NAME;

-- 2. Verify record counts
SELECT 'STAGING' AS table_name, COUNT(*) AS total_records
FROM stg_fault_events
UNION ALL
SELECT 'VEHICLE_MODEL', COUNT(*) FROM vehicle_model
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


-- 3. Compare staging and final event counts
SELECT
    (SELECT COUNT(*) FROM stg_fault_events) AS staging_count,
    (SELECT COUNT(*) FROM fault_event) AS loaded_count,
    (SELECT COUNT(*) FROM stg_fault_events) -
    (SELECT COUNT(*) FROM fault_event) AS difference
FROM dual;


-- 4. Check for missing vehicle models
SELECT COUNT(*) AS missing_models
FROM vehicle v
LEFT JOIN vehicle_model vm
ON v.model_id = vm.model_id
WHERE vm.model_id IS NULL;


-- 5. Check for missing vehicles
SELECT COUNT(*) AS missing_vehicles
FROM fault_event fe
LEFT JOIN vehicle v
ON fe.vehicle_id = v.vehicle_id
WHERE v.vehicle_id IS NULL;


-- 6. Check for missing fault types
SELECT COUNT(*) AS missing_fault_types
FROM fault_event fe
LEFT JOIN fault_type ft
ON fe.fault_id = ft.fault_id
WHERE ft.fault_id IS NULL;


-- 7. Check junction table relationships
SELECT COUNT(*) AS invalid_tool_relationships
FROM fault_type_tool ftt
LEFT JOIN fault_type ft
ON ftt.fault_id = ft.fault_id
LEFT JOIN tool t
ON ftt.tool_id = t.tool_id
WHERE ft.fault_id IS NULL
OR t.tool_id IS NULL;


-- 8. Check duplicate event IDs
SELECT event_id, COUNT(*) AS duplicates
FROM fault_event
GROUP BY event_id
HAVING COUNT(*) > 1;


-- 9. Check invalid fault event values
SELECT COUNT(*) AS invalid_events
FROM fault_event
WHERE mileage_at_fault < 0
OR severity NOT BETWEEN 1 AND 5
OR difficulty NOT BETWEEN 1 AND 5
OR is_compound NOT IN (0, 1);


-- 10. Verify constraints
SELECT
    table_name,
    constraint_name,
    constraint_type,
    status,
    validated
FROM user_constraints
WHERE table_name IN (
    'VEHICLE_MODEL',
    'VEHICLE',
    'FAULT_TYPE',
    'FAULT_EVENT',
    'TOOL',
    'FAULT_TYPE_TOOL'
)
ORDER BY table_name, constraint_type;


-- 11. Verify indexes
SELECT
    index_name,
    table_name,
    uniqueness,
    status,
    tablespace_name
FROM user_indexes
WHERE table_name IN (
    'VEHICLE_MODEL',
    'VEHICLE',
    'FAULT_TYPE',
    'FAULT_EVENT',
    'TOOL',
    'FAULT_TYPE_TOOL'
)
ORDER BY table_name;


-- 12. Verify database objects
SELECT
    object_name,
    object_type,
    status
FROM user_objects
WHERE object_name IN (
    'VEHICLE_MODEL',
    'VEHICLE',
    'FAULT_TYPE',
    'FAULT_EVENT',
    'TOOL',
    'FAULT_TYPE_TOOL',
    'VW_VEHICLE_FAULT_REPORT',
    'VW_FAULT_SUMMARY',
    'VW_VEHICLE_READONLY'
)
ORDER BY object_type, object_name;


-- 13. Test views
SELECT *
FROM vw_vehicle_fault_report
FETCH FIRST 10 ROWS ONLY;

SELECT *
FROM vw_fault_summary
ORDER BY total_fault_events DESC;

SELECT *
FROM vw_vehicle_readonly
FETCH FIRST 10 ROWS ONLY;
