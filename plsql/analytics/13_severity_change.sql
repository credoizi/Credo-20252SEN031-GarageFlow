-- GarageFlow - Vehicle Repair Management System
-- Student: Bizimana Credo |  ID: 20252SEN031 | Group: I


-- Business question: How has recorded fault severity changed for each vehicle?
-- LAG compares the current event to the preceding event of the same vehicle.
SHOW CON_NAME
WITH severity_history AS (
    SELECT vehicle_id,event_id,occurrence_date,severity,
           LAG(severity) OVER (PARTITION BY vehicle_id
               ORDER BY occurrence_date,event_id) AS previous_severity
    FROM fault_event
)
SELECT vehicle_id,event_id,occurrence_date,severity,previous_severity,
       severity-previous_severity AS severity_change
FROM severity_history
WHERE previous_severity IS NOT NULL
ORDER BY severity_change DESC,vehicle_id,occurrence_date,event_id
FETCH FIRST 20 ROWS ONLY;
