-- GarageFlow - Vehicle Repair Management System
-- Student: Bizimana Credo |  ID: 20252SEN031 | Group: I

-- Read-only preflight: verify the actual Phase IV schema before compilation.
SET SERVEROUTPUT ON
SHOW USER
SHOW CON_NAME

SELECT table_name, column_name, data_type, data_length, nullable
FROM user_tab_columns
WHERE table_name IN ('VEHICLE_MODEL','VEHICLE','FAULT_TYPE',
                     'FAULT_EVENT','TOOL','FAULT_TYPE_TOOL')
ORDER BY table_name, column_id;

DECLARE
    v_missing NUMBER;
    v_events NUMBER;
    v_bad NUMBER;
BEGIN
    IF SYS_CONTEXT('USERENV','CON_NAME') <> 'I_20252SEN031_CREDO_GF_DB'
       OR USER <> 'CREDO_ADMIN' THEN
        RAISE_APPLICATION_ERROR(-20090,'Connect as CREDO_ADMIN in the GarageFlow PDB.');
    END IF;

    SELECT COUNT(*) INTO v_missing
    FROM (
        SELECT 'VEHICLE_MODEL' t, 'MODEL_ID' c FROM dual UNION ALL
        SELECT 'VEHICLE_MODEL','VEHICLE_TYPE' FROM dual UNION ALL
        SELECT 'VEHICLE_MODEL','FUEL_TYPE' FROM dual UNION ALL
        SELECT 'VEHICLE','VEHICLE_ID' FROM dual UNION ALL
        SELECT 'VEHICLE','MODEL_ID' FROM dual UNION ALL
        SELECT 'VEHICLE','OWNER_TYPE' FROM dual UNION ALL
        SELECT 'VEHICLE','PRIMARY_ROUTE' FROM dual UNION ALL
        SELECT 'FAULT_TYPE','FAULT_ID' FROM dual UNION ALL
        SELECT 'FAULT_TYPE','FAULT_NAME' FROM dual UNION ALL
        SELECT 'FAULT_TYPE','FAULT_SYSTEM' FROM dual UNION ALL
        SELECT 'FAULT_TYPE','FAULT_CATEGORY' FROM dual UNION ALL
        SELECT 'FAULT_TYPE','COMMON_MILEAGE' FROM dual UNION ALL
        SELECT 'FAULT_TYPE','TYPICAL_SEASON' FROM dual UNION ALL
        SELECT 'FAULT_EVENT','EVENT_ID' FROM dual UNION ALL
        SELECT 'FAULT_EVENT','VEHICLE_ID' FROM dual UNION ALL
        SELECT 'FAULT_EVENT','FAULT_ID' FROM dual UNION ALL
        SELECT 'FAULT_EVENT','OCCURRENCE_DATE' FROM dual UNION ALL
        SELECT 'FAULT_EVENT','MILEAGE_AT_FAULT' FROM dual UNION ALL
        SELECT 'FAULT_EVENT','SEVERITY' FROM dual UNION ALL
        SELECT 'FAULT_EVENT','DIFFICULTY' FROM dual UNION ALL
        SELECT 'FAULT_EVENT','IS_COMPOUND' FROM dual UNION ALL
        SELECT 'FAULT_EVENT','TEMPERATURE_CELSIUS' FROM dual UNION ALL
        SELECT 'FAULT_EVENT','PRESSURE_KPA' FROM dual UNION ALL
        SELECT 'FAULT_EVENT','ENGINE_RPM' FROM dual UNION ALL
        SELECT 'TOOL','TOOL_ID' FROM dual UNION ALL
        SELECT 'TOOL','TOOL_NAME' FROM dual UNION ALL
        SELECT 'FAULT_TYPE_TOOL','FAULT_ID' FROM dual UNION ALL
        SELECT 'FAULT_TYPE_TOOL','TOOL_ID' FROM dual
    ) expected
    WHERE NOT EXISTS (
        SELECT 1 FROM user_tab_columns u
        WHERE u.table_name = expected.t AND u.column_name = expected.c
    );
    IF v_missing > 0 THEN
        RAISE_APPLICATION_ERROR(-20090,'Missing expected Phase IV columns: '||v_missing||
            '. Review the column list above; do not run the installation yet.');
    END IF;

    SELECT COUNT(*) INTO v_bad
    FROM user_tab_columns
    WHERE (table_name, column_name) IN (
       ('VEHICLE_MODEL','MODEL_ID'), ('VEHICLE','MODEL_ID'),
       ('VEHICLE','VEHICLE_ID'), ('FAULT_TYPE','FAULT_ID'),
       ('FAULT_EVENT','EVENT_ID'), ('FAULT_EVENT','VEHICLE_ID'),
       ('FAULT_EVENT','FAULT_ID'), ('FAULT_TYPE_TOOL','FAULT_ID')
    ) AND data_type NOT IN ('VARCHAR2','CHAR','NVARCHAR2','NCHAR');
    IF v_bad > 0 THEN
        RAISE_APPLICATION_ERROR(-20090,'Expected character identifiers; check Phase IV types.');
    END IF;

    SELECT COUNT(*) INTO v_bad FROM user_constraints
    WHERE table_name IN ('VEHICLE_MODEL','VEHICLE','FAULT_TYPE',
                         'FAULT_EVENT','TOOL','FAULT_TYPE_TOOL')
      AND (status <> 'ENABLED' OR validated <> 'VALIDATED');
    IF v_bad > 0 THEN
        RAISE_APPLICATION_ERROR(-20090,'Enable and validate Phase IV constraints first.');
    END IF;

    EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM fault_event' INTO v_events;
    IF v_events = 0 THEN
        RAISE_APPLICATION_ERROR(-20090,'FAULT_EVENT is empty. Finish Phase IV data loading first.');
    END IF;
    DBMS_OUTPUT.PUT_LINE('PREFLIGHT PASSED | loaded fault events: '||v_events);
END;
/
