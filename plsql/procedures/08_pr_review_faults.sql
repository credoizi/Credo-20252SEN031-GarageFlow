-- GarageFlow - Vehicle Repair Management System
-- Student: Bizimana Credo | ID: 20252SEN031 | Group: I

-- Explicit cursor + BULK COLLECT LIMIT: review many fault events in batches.
-- No source records are changed.
CREATE OR REPLACE PROCEDURE pr_review_faults (
    p_min_severity IN fault_event.severity%TYPE,
    p_total_events OUT NUMBER,
    p_total_severity OUT NUMBER,
    p_batch_size IN PLS_INTEGER DEFAULT 100
)
IS
    CURSOR c_events IS
        SELECT event_id, severity
        FROM fault_event
        WHERE severity >= p_min_severity
        ORDER BY event_id;

    TYPE t_events IS TABLE OF c_events%ROWTYPE;
    v_events t_events;
    e_invalid_input EXCEPTION;
BEGIN
    IF fn_valid_severity(p_min_severity) = 0
       OR p_batch_size IS NULL OR p_batch_size <= 0 THEN
        RAISE e_invalid_input;
    END IF;
    p_total_events := 0;
    p_total_severity := 0;

    OPEN c_events;
    LOOP
        FETCH c_events BULK COLLECT INTO v_events LIMIT p_batch_size;
        EXIT WHEN v_events.COUNT = 0;

        p_total_events := p_total_events + v_events.COUNT;
        FOR i IN 1 .. v_events.COUNT LOOP
            p_total_severity := p_total_severity + v_events(i).severity;
        END LOOP;
    END LOOP;
    CLOSE c_events;
EXCEPTION
    WHEN e_invalid_input THEN
        IF c_events%ISOPEN THEN CLOSE c_events; END IF;
        RAISE_APPLICATION_ERROR(-20025,'Severity must be 1-5 and batch size must be positive.');
    WHEN OTHERS THEN
        IF c_events%ISOPEN THEN CLOSE c_events; END IF;
        RAISE_APPLICATION_ERROR(-20029,'Fault review failed: '||SUBSTR(SQLERRM,1,400));
END;
/
SHOW ERRORS PROCEDURE pr_review_faults
