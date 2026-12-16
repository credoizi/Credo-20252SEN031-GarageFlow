-- GarageFlow - Vehicle Repair Management System
-- Student: Bizimana Credo | ID: 20252SEN031 | Group: I

SET SERVEROUTPUT ON
SHOW USER
SHOW CON_NAME
DECLARE
    v_count NUMBER;
BEGIN
    IF SYS_CONTEXT('USERENV','CON_NAME') <> 'I_20252SEN031_CREDO_GF_DB'
       OR SYS_CONTEXT('USERENV','SESSION_USER') <> 'CREDO_ADMIN' THEN
        RAISE_APPLICATION_ERROR(-20100,'Use CREDO_ADMIN in the GarageFlow PDB.');
    END IF;
    SELECT COUNT(*) INTO v_count FROM user_tables
    WHERE table_name IN ('VEHICLE_MODEL','VEHICLE','FAULT_TYPE',
                         'FAULT_EVENT','TOOL','FAULT_TYPE_TOOL');
    IF v_count <> 6 THEN
        RAISE_APPLICATION_ERROR(-20100,'Complete Phase IV first: six business tables required.');
    END IF;
    SELECT COUNT(*) INTO v_count FROM user_tab_columns
    WHERE
        (table_name = 'VEHICLE_MODEL' AND column_name IN ('MODEL_ID', 'VEHICLE_TYPE', 'FUEL_TYPE'))
        OR (table_name = 'VEHICLE' AND column_name IN ('VEHICLE_ID', 'MODEL_ID', 'OWNER_TYPE', 'PRIMARY_ROUTE'))
        OR (table_name = 'FAULT_TYPE' AND column_name IN ('FAULT_ID', 'FAULT_NAME', 'FAULT_SYSTEM', 'FAULT_CATEGORY', 'COMMON_MILEAGE', 'TYPICAL_SEASON'))
        OR (table_name = 'FAULT_EVENT' AND column_name IN ('EVENT_ID', 'VEHICLE_ID', 'FAULT_ID', 'OCCURRENCE_DATE', 'MILEAGE_AT_FAULT', 'SEVERITY', 'DIFFICULTY', 'IS_COMPOUND', 'TEMPERATURE_CELSIUS', 'PRESSURE_KPA', 'ENGINE_RPM'))
        OR (table_name = 'TOOL' AND column_name IN ('TOOL_ID', 'TOOL_NAME'))
        OR (table_name = 'FAULT_TYPE_TOOL' AND column_name IN ('FAULT_ID', 'TOOL_ID'));
    IF v_count <> 28 THEN
        RAISE_APPLICATION_ERROR(-20100,'Phase IV column mismatch; review the column list.');
    END IF;
    SELECT COUNT(*) INTO v_count FROM fault_event;
    IF v_count=0 THEN
        RAISE_APPLICATION_ERROR(-20100,'Load the Phase IV fault-event dataset first.');
    END IF;
    DBMS_OUTPUT.PUT_LINE('PREFLIGHT PASSED: six original business tables found.');
END;
/
SELECT table_name,column_name,data_type,data_length,nullable
FROM user_tab_columns
WHERE table_name IN ('VEHICLE_MODEL','VEHICLE','FAULT_TYPE','FAULT_EVENT','TOOL','FAULT_TYPE_TOOL')
ORDER BY table_name,column_id;
SELECT COUNT(*) AS loaded_fault_events FROM fault_event;
