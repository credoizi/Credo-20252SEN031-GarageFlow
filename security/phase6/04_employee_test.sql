-- GarageFlow - Vehicle Repair Management System
-- Student: Bizimana Credo | Student ID: 20252SEN031 | Group: I
-- Course: INSY 8311 - Database Development with PL/SQL
-- Phase VI - Advanced Programming and Auditing | Oracle 21c

-- Connect as GF_EMP_TEST using the GarageFlow PDB service.
-- Expected policy/permission errors are intentional.
SHOW USER
SHOW CON_NAME
SELECT COUNT(*) AS visible_vehicles FROM credo_admin.vehicle;
SELECT TO_CHAR(SYSTIMESTAMP AT TIME ZONE '+02:00','YYYY-MM-DD HH24:MI:SS') AS kigali_time FROM dual;
-- Denied on real weekday/holiday; may succeed with zero rows on other days.
UPDATE credo_admin.vehicle SET owner_type=owner_type WHERE 1=0;
ROLLBACK;
-- Employee cannot use the owner-only test date.
BEGIN
    credo_admin.pkg_gf_guard.set_test_date(DATE '2027-01-09');
END;
/
DELETE FROM credo_admin.holidays WHERE 1=0;
ROLLBACK;
