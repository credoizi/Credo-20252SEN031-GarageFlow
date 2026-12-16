-- GarageFlow - Vehicle Repair Management System
-- Student: Bizimana Credo |  ID: 20252SEN031 | Group: I

-- Business question: What is each vehicle's latest recorded fault?
-- ROW_NUMBER chooses one latest event per vehicle, using event ID to break ties.
SHOW CON_NAME
WITH event_order AS (
    SELECT fe.vehicle_id, fe.event_id, fe.occurrence_date,
           fe.severity, ft.fault_name,
           ROW_NUMBER() OVER (PARTITION BY fe.vehicle_id
               ORDER BY fe.occurrence_date DESC,fe.event_id DESC) AS rn
    FROM fault_event fe JOIN fault_type ft ON ft.fault_id=fe.fault_id
)
SELECT vehicle_id,event_id,occurrence_date,fault_name,severity
FROM event_order WHERE rn=1
ORDER BY occurrence_date DESC,vehicle_id
FETCH FIRST 20 ROWS ONLY;
