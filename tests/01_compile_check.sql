-- GarageFlow - Vehicle Repair Management System
-- Student: Bizimana Credo | ID: 20252SEN031 | Group: I

SHOW USER
SHOW CON_NAME

SELECT object_name, object_type, status
FROM user_objects
WHERE object_name IN ('FN_VALID_SEVERITY','FN_FAULT_NAME',
       'FN_VEHICLE_FAULT_COUNT','FN_VEHICLE_AVG_SEVERITY',
       'PR_REGISTER_VEHICLE','PR_RECORD_FAULT','PR_UPDATE_FAULT_SEVERITY',
       'PR_REVIEW_FAULTS','PKG_GARAGEFLOW')
  AND object_type IN ('FUNCTION','PROCEDURE','PACKAGE','PACKAGE BODY')
ORDER BY object_type, object_name;

SELECT name, type, line, position, text
FROM user_errors
WHERE name IN ('FN_VALID_SEVERITY','FN_FAULT_NAME',
       'FN_VEHICLE_FAULT_COUNT','FN_VEHICLE_AVG_SEVERITY',
       'PR_REGISTER_VEHICLE','PR_RECORD_FAULT','PR_UPDATE_FAULT_SEVERITY',
       'PR_REVIEW_FAULTS','PKG_GARAGEFLOW')
  AND attribute = 'ERROR'
ORDER BY name, type, sequence;

-- Expected: 10 VALID objects and zero error rows.
