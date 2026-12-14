-- Project: GARAGEFLOW - VEHICLE REPAIR MANAGEMENT SYSTEM
-- Names: Bizimana Credo
-- ID: 20252SEN031
-- Group: I



-- Run CDB-level checks as SYSDBA.
SHOW CON_NAME;
SELECT name, log_mode FROM v$database;

SELECT name, open_mode
FROM v$pdbs
WHERE name = 'I_20252SEN031_CREDO_GF_DB';

-- Switch to the GarageFlow PDB for the remaining checks.
ALTER SESSION SET CONTAINER = i_20252sen031_credo_gf_db;

SELECT username, default_tablespace, temporary_tablespace
FROM dba_users WHERE username = 'CREDO_ADMIN';

SELECT tablespace_name, contents
FROM dba_tablespaces
WHERE tablespace_name IN
('GARAGEFLOW_DATA', 'GARAGEFLOW_IDX', 'GARAGEFLOW_TEMP')
ORDER BY tablespace_name;

SELECT tablespace_name, file_name,
       ROUND(bytes/1024/1024, 2) AS size_mb,
       autoextensible,
       ROUND(maxbytes/1024/1024, 2) AS max_size_mb
FROM dba_data_files
WHERE tablespace_name IN ('GARAGEFLOW_DATA', 'GARAGEFLOW_IDX')
UNION ALL
SELECT tablespace_name, file_name,
       ROUND(bytes/1024/1024, 2), autoextensible,
       ROUND(maxbytes/1024/1024, 2)
FROM dba_temp_files
WHERE tablespace_name = 'GARAGEFLOW_TEMP'
ORDER BY tablespace_name;

-- MAX_BYTES = -1 means UNLIMITED.
SELECT username, tablespace_name, max_bytes
FROM dba_ts_quotas WHERE username = 'CREDO_ADMIN'
ORDER BY tablespace_name;
