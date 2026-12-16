-- GarageFlow - Vehicle Repair Management System
-- Student: Bizimana Credo | ID: 20252SEN031 | Group: I

CREATE OR REPLACE PACKAGE BODY pkg_gf_guard AS
    g_test_date DATE;

    PROCEDURE require_owner IS
    BEGIN
        IF SYS_CONTEXT('USERENV','SESSION_USER') <> 'CREDO_ADMIN' THEN
            RAISE_APPLICATION_ERROR(-20102,'Only the schema owner can simulate dates.');
        END IF;
    END;

    PROCEDURE set_test_date(p_date IN DATE) IS
    BEGIN
        require_owner;
        IF p_date IS NULL THEN
            RAISE_APPLICATION_ERROR(-20103,'Use clear_test_date to restore the real date.');
        END IF;
        g_test_date := TRUNC(p_date);
    END;

    PROCEDURE clear_test_date IS
    BEGIN
        require_owner;
        g_test_date := NULL;
    END;

    FUNCTION effective_date RETURN DATE IS
        v_today DATE;
    BEGIN
        IF g_test_date IS NOT NULL THEN RETURN g_test_date; END IF;
        SELECT TRUNC(CAST(SYSTIMESTAMP AT TIME ZONE '+02:00' AS DATE)) INTO v_today FROM dual;
        RETURN v_today;
    END;

    -- Autonomous transaction commits the audit only, not business DML.
    PROCEDURE write_audit(p_table IN VARCHAR2,p_operation IN VARCHAR2,
                         p_date IN DATE,p_result IN VARCHAR2,p_reason IN VARCHAR2,
                         p_audit_id OUT NUMBER) IS
        PRAGMA AUTONOMOUS_TRANSACTION;
        v_test CHAR(1) := 'N';
    BEGIN
        IF g_test_date IS NOT NULL THEN v_test := 'Y'; END IF;
        INSERT INTO gf_audit_log(attempt_user,attempt_time,effective_date,table_name,
                 operation,result,reason,test_mode,session_id)
        VALUES(SYS_CONTEXT('USERENV','SESSION_USER'),SYSTIMESTAMP,p_date,p_table,
                 p_operation,p_result,p_reason,v_test,SYS_CONTEXT('USERENV','SESSIONID'))
        RETURNING audit_id INTO p_audit_id;
        COMMIT;
    EXCEPTION WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
    END;

    PROCEDURE check_and_log(p_table IN VARCHAR2,p_operation IN VARCHAR2,p_audit_id OUT NUMBER) IS
        v_date DATE := effective_date;
        v_reason VARCHAR2(250);
    BEGIN
        v_reason := fn_gf_block_reason(v_date);
        IF v_reason IS NOT NULL THEN
            write_audit(p_table,p_operation,v_date,'DENIED',v_reason,p_audit_id);
            RAISE_APPLICATION_ERROR(-20101,'GarageFlow: '||p_operation||' denied on '||
                p_table||'. '||v_reason||'. Changes allowed only on non-holiday weekends.');
        END IF;
        write_audit(p_table,p_operation,v_date,'ALLOWED','Non-holiday weekend',p_audit_id);
    END;

    PROCEDURE finish_audit(p_audit_id IN NUMBER,p_rows IN NUMBER) IS
        PRAGMA AUTONOMOUS_TRANSACTION;
    BEGIN
        UPDATE gf_audit_log SET rows_affected=p_rows WHERE audit_id=p_audit_id;
        COMMIT;
    EXCEPTION WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
    END;
END pkg_gf_guard;
/
SHOW ERRORS PACKAGE BODY pkg_gf_guard
