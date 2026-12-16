-- GarageFlow - Vehicle Repair Management System
-- Student: Bizimana Credo | Student ID: 20252SEN031 | Group: I
-- Course: INSY 8311 - Database Development with PL/SQL
-- Phase VI - Advanced Programming and Auditing | Oracle 21c

SHOW CON_NAME
SELECT audit_id,attempt_user,
       TO_CHAR(attempt_time,'YYYY-MM-DD HH24:MI:SS TZH:TZM') AS attempt_time,
       TO_CHAR(effective_date,'YYYY-MM-DD') AS effective_date,
       table_name,operation,result,reason,rows_affected,test_mode
FROM gf_audit_log ORDER BY audit_id DESC FETCH FIRST 100 ROWS ONLY;
SELECT attempt_user,table_name,operation,result,COUNT(*) AS attempts
FROM gf_audit_log GROUP BY attempt_user,table_name,operation,result
ORDER BY attempt_user,table_name,operation,result;
-- ALLOWED means the calendar check passed, not a guaranteed commit.
