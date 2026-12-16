-- GarageFlow - Vehicle Repair Management System
-- Student: Bizimana Credo | ID: 20252SEN031 | Group: I


-- Business question: Which vehicle models have the most recorded faults
-- within each vehicle type? RANK compares the models within each group.
SHOW CON_NAME
WITH model_counts AS (
    SELECT vm.vehicle_type,vm.model_id,COUNT(fe.event_id) AS event_count
    FROM vehicle_model vm
    LEFT JOIN vehicle v ON v.model_id=vm.model_id
    LEFT JOIN fault_event fe ON fe.vehicle_id=v.vehicle_id
    GROUP BY vm.vehicle_type,vm.model_id
)
SELECT vehicle_type,model_id,event_count,
       RANK() OVER (PARTITION BY vehicle_type ORDER BY event_count DESC) AS model_rank
FROM model_counts
ORDER BY vehicle_type,model_rank,model_id
FETCH FIRST 30 ROWS ONLY;
