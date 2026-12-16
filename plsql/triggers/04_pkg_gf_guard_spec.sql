-- GarageFlow - Vehicle Repair Management System
-- Student: Bizimana Credo | ID: 20252SEN031 | Group: I

-- Do not grant this package to employees, viewers or PUBLIC.
CREATE OR REPLACE PACKAGE pkg_gf_guard AUTHID DEFINER AS
    PROCEDURE set_test_date(p_date IN DATE);
    PROCEDURE clear_test_date;
    FUNCTION effective_date RETURN DATE;
    PROCEDURE check_and_log(p_table IN VARCHAR2,p_operation IN VARCHAR2,p_audit_id OUT NUMBER);
    PROCEDURE finish_audit(p_audit_id IN NUMBER,p_rows IN NUMBER);
END pkg_gf_guard;
/
SHOW ERRORS PACKAGE pkg_gf_guard
