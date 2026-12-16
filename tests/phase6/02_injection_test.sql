-- GarageFlow - Vehicle Repair Management System
-- Student: Bizimana Credo | Student ID: 20252SEN031 | Group: I
-- Course: INSY 8311 - Database Development with PL/SQL
-- Phase VI - Advanced Programming and Auditing | Oracle 21c

-- The SQL-like string is a literal, not executable SQL.
SET SERVEROUTPUT ON
SHOW USER
SHOW CON_NAME
DECLARE
    v_name fault_type.fault_name%TYPE;
    v_expected NUMBER;
    v_actual NUMBER;
    v_payload VARCHAR2(100) := q'[x' OR '1'='1 --]';
BEGIN
    SELECT fault_name INTO v_name FROM fault_type WHERE ROWNUM=1;
    SELECT COUNT(*) INTO v_expected FROM fault_type WHERE fault_name=v_name;
    v_actual:=fn_gf_fault_matches(v_name);
    DBMS_OUTPUT.PUT_LINE('Normal lookup | expected='||v_expected||' | actual='||v_actual);
    IF v_actual<>v_expected THEN RAISE_APPLICATION_ERROR(-20106,'Normal lookup failed.'); END IF;
    v_actual:=fn_gf_fault_matches(v_payload);
    DBMS_OUTPUT.PUT_LINE('SQL-like input: '||v_payload);
    DBMS_OUTPUT.PUT_LINE('Injection test | expected=0 | actual='||v_actual);
    IF v_actual<>0 THEN RAISE_APPLICATION_ERROR(-20106,'Unexpected matching literal.'); END IF;
    DBMS_OUTPUT.PUT_LINE('PASS: SQL injection input did not alter the query.');
END;
/
