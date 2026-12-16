-- GarageFlow - Vehicle Repair Management System
-- Student: Bizimana Credo |  ID: 20252SEN031 | Group: I

-- Run using F5 from this saved file; @@ resolves paths relative to the script.
-- If SQL Developer cannot resolve @@, open the numbered files individually.
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK
@@00_preflight.sql
@@functions/01_fn_valid_severity.sql
@@functions/02_fn_fault_name.sql
@@functions/03_fn_vehicle_fault_count.sql
@@functions/04_fn_vehicle_avg_severity.sql
@@procedures/05_pr_register_vehicle.sql
@@procedures/06_pr_record_fault.sql
@@procedures/07_pr_update_fault_severity.sql
@@procedures/08_pr_review_faults.sql
@@packages/09_pkg_garageflow_spec.sql
@@packages/10_pkg_garageflow_body.sql

-- CREATE OR REPLACE can finish with compilation warnings; explicitly check.
DECLARE
    v_valid NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_valid
    FROM user_objects
    WHERE object_name IN ('FN_VALID_SEVERITY','FN_FAULT_NAME',
       'FN_VEHICLE_FAULT_COUNT','FN_VEHICLE_AVG_SEVERITY',
       'PR_REGISTER_VEHICLE','PR_RECORD_FAULT','PR_UPDATE_FAULT_SEVERITY',
       'PR_REVIEW_FAULTS','PKG_GARAGEFLOW')
      AND object_type IN ('FUNCTION','PROCEDURE','PACKAGE','PACKAGE BODY')
      AND status = 'VALID';
    IF v_valid <> 10 THEN
        RAISE_APPLICATION_ERROR(-20091,'Expected 10 VALID objects. Run compilation check and fix errors.');
    END IF;
END;
/
PROMPT Phase V installation completed. Run the tests next.
WHENEVER SQLERROR CONTINUE
