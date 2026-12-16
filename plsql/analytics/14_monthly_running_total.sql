-- GarageFlow - Vehicle Repair Management System
-- Student: Bizimana Credo |  ID: 20252SEN031 | Group: I

-- Business question: How many fault events accumulated over time?
-- SUM OVER calculates a running total from monthly event counts.
SHOW CON_NAME
WITH monthly_counts AS (
    SELECT TRUNC(occurrence_date,'MM') AS event_month,COUNT(*) AS event_count
    FROM fault_event
    GROUP BY TRUNC(occurrence_date,'MM')
)
SELECT TO_CHAR(event_month,'YYYY-MM') AS fault_month,event_count,
       SUM(event_count) OVER (ORDER BY event_month
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_total
FROM monthly_counts
ORDER BY event_month;
