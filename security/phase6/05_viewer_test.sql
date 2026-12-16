-- GarageFlow - Vehicle Repair Management System
-- Student: Bizimana Credo | Student ID: 20252SEN031 | Group: I

-- Connect as GF_VIEW_TEST using the same PDB service.
SHOW USER
SHOW CON_NAME
SELECT COUNT(*) AS readable_vehicles FROM credo_admin.vehicle;
UPDATE credo_admin.vehicle SET owner_type=owner_type WHERE 1=0;
-- Expected ORA-01031 insufficient privileges.
ROLLBACK;
SELECT COUNT(*) FROM credo_admin.gf_audit_log;
-- Expected ORA-00942 or ORA-01031: no access.
