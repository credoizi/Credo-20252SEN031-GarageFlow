-- Project: GARAGEFLOW - VEHICLE REPAIR MANAGEMENT SYSTEM
-- Names: Bizimana Credo
-- ID: 20252SEN031
-- Group: I

--Data tablespace – 100 MB--

CREATE TABLESPACE garageflow_data
DATAFILE 'C:\ORACLE\ORADATA\ORCL\I_20252SEN031_CREDO_GF_DB\garageflow_data01.dbf'
SIZE 100M
AUTOEXTEND ON
NEXT 10M
MAXSIZE 1G;

--Index tablespace – 50 MB

CREATE TABLESPACE garageflow_idx
DATAFILE 'C:\ORACLE\ORADATA\ORCL\I_20252SEN031_CREDO_GF_DB\garageflow_idx01.dbf'
SIZE 50M
AUTOEXTEND ON
NEXT 10M
MAXSIZE 500M;

--Temporary tablespace – 50 MB

CREATE TEMPORARY TABLESPACE garageflow_temp
TEMPFILE 'C:\ORACLE\ORADATA\ORCL\I_20252SEN031_CREDO_GF_DB\garageflow_temp01.dbf'
SIZE 50M
AUTOEXTEND ON
NEXT 10M
MAXSIZE 500M;


ALTER USER credo_admin DEFAULT TABLESPACE garageflow_data;
ALTER USER credo_admin TEMPORARY TABLESPACE garageflow_temp;
ALTER USER credo_admin QUOTA UNLIMITED ON garageflow_data;
ALTER USER credo_admin QUOTA UNLIMITED ON garageflow_idx;

SELECT tablespace_name, contents
FROM dba_tablespaces
WHERE tablespace_name LIKE 'GARAGEFLOW%'
ORDER BY tablespace_name;

SELECT username, default_tablespace, temporary_tablespace
FROM dba_users WHERE username = 'CREDO_ADMIN';

-- MAX_BYTES = -1 means UNLIMITED.
SELECT username, tablespace_name, max_bytes
FROM dba_ts_quotas WHERE username = 'CREDO_ADMIN';
