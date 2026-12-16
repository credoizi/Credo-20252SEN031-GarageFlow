-- GarageFlow - Vehicle Repair Management System
-- Student: Bizimana Credo | ID: 20252SEN031 | Group: I

-- Run in a fresh connection with no pending unrelated changes.
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK
SET SERVEROUTPUT ON SIZE UNLIMITED
@@01_compile_check.sql
@@02_business_tests.sql
@@03_transaction_tests.sql
WHENEVER SQLERROR CONTINUE
