-- GarageFlow - Vehicle Repair Management System
-- Student: Bizimana Credo | Student ID: 20252SEN031 | Group: I
-- Course: INSY 8311 - Database Development with PL/SQL
-- Phase VI - Advanced Programming and Auditing | Oracle 21c

SHOW CON_NAME
SELECT holiday_date,holiday_name FROM holidays ORDER BY holiday_date;
WITH limits AS (
    SELECT ADD_MONTHS(TRUNC(CAST(SYSTIMESTAMP AT TIME ZONE '+02:00' AS DATE),'MM'),1) AS month_start
    FROM dual
)
SELECT h.holiday_date,h.holiday_name FROM holidays h CROSS JOIN limits l
WHERE h.holiday_date>=l.month_start AND h.holiday_date<ADD_MONTHS(l.month_start,1)
ORDER BY h.holiday_date;
SELECT TO_CHAR(pkg_gf_guard.effective_date(),'YYYY-MM-DD') AS effective_date,
       NVL(fn_gf_block_reason(pkg_gf_guard.effective_date()),'ALLOWED') AS calendar_status
FROM dual;
