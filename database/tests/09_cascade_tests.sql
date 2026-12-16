
/*
    Student Name : Bizimana Credo
    ID           : 20252SEN031
    Group        : I
    Project      : GARAGEFLOW
    
*/

SET SERVEROUTPUT ON;

-- 1. Test ON DELETE CASCADE
DECLARE
    v_tool_id NUMBER;
    v_count NUMBER;
BEGIN
    SAVEPOINT cascade_test;

    INSERT INTO fault_type
    (fault_id, fault_name, fault_system,
     fault_category, common_mileage, typical_season)
    VALUES
    ('T9999', 'Test Fault', 'Engine',
     'Mechanical', 1000, 'Summer');

    INSERT INTO tool(tool_name)
    VALUES ('TEMP_CASCADE_TOOL')
    RETURNING tool_id INTO v_tool_id;

    INSERT INTO fault_type_tool(fault_id, tool_id)
    VALUES ('T9999', v_tool_id);

    SELECT COUNT(*) INTO v_count
    FROM fault_type_tool
    WHERE fault_id = 'T9999';

    DBMS_OUTPUT.PUT_LINE(
        'Child records before deletion: ' || v_count
    );

    DELETE FROM fault_type
    WHERE fault_id = 'T9999';

    SELECT COUNT(*) INTO v_count
    FROM fault_type_tool
    WHERE fault_id = 'T9999';

    DBMS_OUTPUT.PUT_LINE(
        'Child records after deletion: ' || v_count
    );

    IF v_count = 0 THEN
        DBMS_OUTPUT.PUT_LINE('CASCADE TEST PASSED');
    ELSE
        DBMS_OUTPUT.PUT_LINE('CASCADE TEST FAILED');
    END IF;

    ROLLBACK TO cascade_test;

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO cascade_test;
        RAISE;
END;
/

-- 2. Test NO ACTION
DECLARE
    v_vehicle_id vehicle.vehicle_id%TYPE;
BEGIN
    SAVEPOINT no_action_test;

    SELECT vehicle_id
    INTO v_vehicle_id
    FROM fault_event
    WHERE ROWNUM = 1;

    DELETE FROM vehicle
    WHERE vehicle_id = v_vehicle_id;

    DBMS_OUTPUT.PUT_LINE('NO ACTION TEST FAILED');

    ROLLBACK TO no_action_test;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK TO no_action_test;
        DBMS_OUTPUT.PUT_LINE(
            'TEST NOT RUN: Load fault events first.'
        );
    WHEN OTHERS THEN
        ROLLBACK TO no_action_test;

        IF SQLCODE = -2292 THEN
            DBMS_OUTPUT.PUT_LINE(
                'NO ACTION TEST PASSED: ' || SQLERRM
            );
        ELSE
            RAISE;
        END IF;
END;
/

-- 3. Verify foreign-key delete rules
SELECT
    table_name,
    constraint_name,
    delete_rule,
    status
FROM user_constraints
WHERE constraint_type = 'R'
AND table_name IN (
    'VEHICLE',
    'FAULT_EVENT',
    'FAULT_TYPE_TOOL'
)
ORDER BY table_name;
