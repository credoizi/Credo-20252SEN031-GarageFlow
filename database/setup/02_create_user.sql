-- Project: GARAGEFLOW - VEHICLE REPAIR MANAGEMENT SYSTEM
-- Names: Bizimana Credo
-- ID: 20252SEN031
-- Group: I

ALTER SESSION SET CONTAINER = i_20252sen031_credo_gf_db;
GRANT DBA TO credo_admin;

SELECT username FROM dba_users WHERE username = 'CREDO_ADMIN';
SELECT grantee, granted_role
FROM dba_role_privs WHERE grantee = 'CREDO_ADMIN';
