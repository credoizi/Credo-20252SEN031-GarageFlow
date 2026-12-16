
/*
    Student Name : Bizimana Credo
    ID           : 20252SEN031
    Group        : I
    Project      : GARAGEFLOW
*/

-- 1. Display registered vehicles
SELECT *
FROM vehicle
FETCH FIRST 20 ROWS ONLY;


-- 2. Display vehicle fault reports
SELECT *
FROM vw_vehicle_fault_report
FETCH FIRST 20 ROWS ONLY;


-- 3. Most common vehicle faults
SELECT
    ft.fault_id,
    ft.fault_name,
    COUNT(fe.event_id) AS total_events
FROM fault_type ft
JOIN fault_event fe
ON ft.fault_id = fe.fault_id
GROUP BY ft.fault_id, ft.fault_name
ORDER BY total_events DESC
FETCH FIRST 10 ROWS ONLY;


-- 4. Vehicles with the most recorded faults
SELECT
    vehicle_id,
    COUNT(*) AS total_faults
FROM fault_event
GROUP BY vehicle_id
ORDER BY total_faults DESC
FETCH FIRST 10 ROWS ONLY;


-- 5. High-severity fault events
SELECT
    event_id,
    vehicle_id,
    fault_id,
    occurrence_date,
    severity
FROM fault_event
WHERE severity >= 4
ORDER BY severity DESC
FETCH FIRST 20 ROWS ONLY;


-- 6. Required repair tools for each fault
SELECT
    ft.fault_id,
    ft.fault_name,
    t.tool_name
FROM fault_type ft
JOIN fault_type_tool ftt
ON ft.fault_id = ftt.fault_id
JOIN tool t
ON ftt.tool_id = t.tool_id
ORDER BY ft.fault_name, t.tool_name;


-- 7. Fault events by vehicle type
SELECT
    vm.vehicle_type,
    COUNT(fe.event_id) AS total_faults
FROM vehicle_model vm
JOIN vehicle v
ON vm.model_id = v.model_id
JOIN fault_event fe
ON v.vehicle_id = fe.vehicle_id
GROUP BY vm.vehicle_type
ORDER BY total_faults DESC;


-- 8. Average severity by fault system
SELECT
    ft.fault_system,
    ROUND(AVG(fe.severity), 2) AS average_severity
FROM fault_type ft
JOIN fault_event fe
ON ft.fault_id = fe.fault_id
GROUP BY ft.fault_system
ORDER BY average_severity DESC;


-- 9. Events above average mileage
SELECT
    event_id,
    vehicle_id,
    mileage_at_fault
FROM fault_event
WHERE mileage_at_fault > (
    SELECT AVG(mileage_at_fault)
    FROM fault_event
)
FETCH FIRST 20 ROWS ONLY;


-- 10. Monthly fault report
SELECT
    TO_CHAR(occurrence_date, 'YYYY-MM') AS fault_month,
    COUNT(*) AS total_faults
FROM fault_event
GROUP BY TO_CHAR(occurrence_date, 'YYYY-MM')
ORDER BY fault_month;


-- 11. Vehicles with more than five faults
SELECT
    vehicle_id,
    COUNT(*) AS total_faults
FROM fault_event
GROUP BY vehicle_id
HAVING COUNT(*) > 5
ORDER BY total_faults DESC;


-- 12. Update optimizer statistics
BEGIN
    DBMS_STATS.GATHER_TABLE_STATS(
        ownname => USER,
        tabname => 'FAULT_EVENT',
        cascade => TRUE
    );
END;
/


-- 13. Execution plan using a full table scan
EXPLAIN PLAN SET STATEMENT_ID = 'GF_FULL_SCAN'
FOR
SELECT /*+ FULL(fe) */ *
FROM fault_event fe
WHERE fault_id = (
    SELECT MIN(fault_id)
    FROM fault_type
);

SELECT *
FROM TABLE(
    DBMS_XPLAN.DISPLAY(
        'PLAN_TABLE',
        'GF_FULL_SCAN',
        'TYPICAL'
    )
);


-- 14. Execution plan requesting index access
EXPLAIN PLAN SET STATEMENT_ID = 'GF_INDEX_SCAN'
FOR
SELECT /*+ INDEX(fe idx_fault_event_fault_date) */ *
FROM fault_event fe
WHERE fault_id = (
    SELECT MIN(fault_id)
    FROM fault_type
);

SELECT *
FROM TABLE(
    DBMS_XPLAN.DISPLAY(
        'PLAN_TABLE',
        'GF_INDEX_SCAN',
        'TYPICAL'
    )
);

