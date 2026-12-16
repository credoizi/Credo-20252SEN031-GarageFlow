
/*
    Student Name : Bizimana Credo
    ID           : 20252SEN031
    Group        : I
    Project      : GARAGEFLOW
*/

SET SERVEROUTPUT ON;

-- 1. PRIMARY KEY test
BEGIN
    SAVEPOINT test_pk;

    INSERT INTO vehicle_model
    (model_id, vehicle_type, fuel_type)
    VALUES ('TEST_PK_01', 'Test', 'Petrol');

    INSERT INTO vehicle_model
    (model_id, vehicle_type, fuel_type)
    VALUES ('TEST_PK_01', 'Test', 'Petrol');

    DBMS_OUTPUT.PUT_LINE('PK TEST FAILED');
    ROLLBACK TO test_pk;

EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        ROLLBACK TO test_pk;
        DBMS_OUTPUT.PUT_LINE('PK TEST PASSED: ' || SQLERRM);
    WHEN OTHERS THEN
        ROLLBACK TO test_pk;
        RAISE;
END;
/

-- 2. FOREIGN KEY test
BEGIN
    SAVEPOINT test_fk;

    INSERT INTO vehicle
    (vehicle_id, model_id, owner_type, primary_route)
    VALUES ('TEST_FK_01', 'INVALID_MODEL', 'Private', 'Urban');

    DBMS_OUTPUT.PUT_LINE('FK TEST FAILED');
    ROLLBACK TO test_fk;

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO test_fk;
        IF SQLCODE = -2291 THEN
            DBMS_OUTPUT.PUT_LINE('FK TEST PASSED: ' || SQLERRM);
        ELSE
            RAISE;
        END IF;
END;
/

-- 3. CHECK constraint test
BEGIN
    SAVEPOINT test_ck;

    INSERT INTO fault_type
    (fault_id, fault_name, fault_system,
     fault_category, common_mileage, typical_season)
    VALUES
    ('T9999', 'Test Fault', 'Engine',
     'Mechanical', -100, 'Summer');

    DBMS_OUTPUT.PUT_LINE('CHECK TEST FAILED');
    ROLLBACK TO test_ck;

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO test_ck;
        IF SQLCODE = -2290 THEN
            DBMS_OUTPUT.PUT_LINE('CHECK TEST PASSED: ' || SQLERRM);
        ELSE
            RAISE;
        END IF;
END;
/

-- 4. UNIQUE constraint test
BEGIN
    SAVEPOINT test_uq;

    INSERT INTO tool(tool_name)
    VALUES ('TEMP_TEST_TOOL');

    INSERT INTO tool(tool_name)
    VALUES ('TEMP_TEST_TOOL');

    DBMS_OUTPUT.PUT_LINE('UNIQUE TEST FAILED');
    ROLLBACK TO test_uq;

EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        ROLLBACK TO test_uq;
        DBMS_OUTPUT.PUT_LINE('UNIQUE TEST PASSED: ' || SQLERRM);
    WHEN OTHERS THEN
        ROLLBACK TO test_uq;
        RAISE;
END;
/

-- 5. NOT NULL constraint test
BEGIN
    SAVEPOINT test_nn;

    INSERT INTO tool(tool_name)
    VALUES (NULL);

    DBMS_OUTPUT.PUT_LINE('NOT NULL TEST FAILED');
    ROLLBACK TO test_nn;

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO test_nn;
        IF SQLCODE = -1400 THEN
            DBMS_OUTPUT.PUT_LINE('NOT NULL TEST PASSED: ' || SQLERRM);
        ELSE
            RAISE;
        END IF;
END;
/

-- 6. Automatically generated tool ID test
DECLARE
    v_tool_id NUMBER;
BEGIN
    SAVEPOINT test_identity;

    INSERT INTO tool(tool_name)
    VALUES ('TEMP_IDENTITY_TOOL')
    RETURNING tool_id INTO v_tool_id;

    DBMS_OUTPUT.PUT_LINE(
        'Generated tool ID: ' || v_tool_id
    );

    ROLLBACK TO test_identity;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO test_identity;
        RAISE;
END;
/
