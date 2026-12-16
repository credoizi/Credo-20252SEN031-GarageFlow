-- GarageFlow - Vehicle Repair Management System
-- Student: Bizimana Credo | Student ID: 20252SEN031 | Group: I
-- Course: INSY 8311 - Database Development with PL/SQL
-- Phase VI - Advanced Programming and Auditing | Oracle 21c

-- Connect as GF_VIEW_TEST using the same PDB service.
SET SERVEROUTPUT ON
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK
SHOW USER
SHOW CON_NAME
BEGIN
    IF SYS_CONTEXT('USERENV','SESSION_USER') <> 'GF_VIEW_TEST'
       OR SYS_CONTEXT('USERENV','CON_NAME') <> 'I_20252SEN031_CREDO_GF_DB' THEN
        RAISE_APPLICATION_ERROR(-20100,'Wrong connection. Connect as GF_VIEW_TEST to the GarageFlow PDB.');
    END IF;
END;
/
WHENEVER SQLERROR CONTINUE
SELECT COUNT(*) AS readable_vehicles FROM credo_admin.vehicle;
UPDATE credo_admin.vehicle SET owner_type=owner_type WHERE 1=0;
-- Expected ORA-01031 insufficient privileges.
ROLLBACK;
SELECT COUNT(*) FROM credo_admin.gf_audit_log;
-- Expected ORA-00942 or ORA-01031: no access.
