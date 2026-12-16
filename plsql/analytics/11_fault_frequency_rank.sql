-- GarageFlow - Vehicle Repair Management System
-- Student: Bizimana Credo | ID: 20252SEN031 | Group: I


-- Business question: Which fault types occur most often?
-- DENSE_RANK gives equal counts the same rank, without gaps.
SHOW CON_NAME
WITH fault_counts AS (
    SELECT ft.fault_id, ft.fault_name, COUNT(fe.event_id) AS event_count
    FROM fault_type ft LEFT JOIN fault_event fe ON fe.fault_id=ft.fault_id
    GROUP BY ft.fault_id, ft.fault_name
)
SELECT fault_id, fault_name, event_count,
       DENSE_RANK() OVER (ORDER BY event_count DESC) AS frequency_rank
FROM fault_counts
ORDER BY frequency_rank, fault_id
FETCH FIRST 20 ROWS ONLY;
