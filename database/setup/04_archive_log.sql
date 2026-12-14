-- Project: GARAGEFLOW - VEHICLE REPAIR MANAGEMENT SYSTEM
-- Names: Bizimana Credo
-- ID: 20252SEN031
-- Group: I


-- ARCHIVELOG is a CDB-level setting, not a PDB-level setting.
-- All PDBs share the CDB redo log system.
-- Therefore, ARCHIVELOG cannot be enabled for only one PDB.
-- Changing this setting affects the entire container database.
--
-- Check the current mode as SYSDBA:
SELECT log_mode FROM v$database;


SHUTDOWN IMMEDIATE;
STARTUP MOUNT;
ALTER DATABASE ARCHIVELOG;
ALTER DATABASE OPEN;

-- Reconnect as SYSDBA and verify:
SELECT log_mode FROM v$database;
