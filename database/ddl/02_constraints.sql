
/*
    Student Name : Bizimana Credo
    ID   : 20252SEN031
    Group        : I
    Project      : GARAGEFLOW - VEHICLE REPAIR MANAGEMENT SYSTEM
*/

-- 1. Remove existing bridge-table foreign keys
ALTER TABLE fault_type_tool
DROP CONSTRAINT fk_fault_type_tool_fault_type;

ALTER TABLE fault_type_tool
DROP CONSTRAINT fk_fault_type_tool_tool;


-- 2. Recreate foreign keys using ON DELETE CASCADE
ALTER TABLE fault_type_tool
ADD CONSTRAINT fk_fault_type_tool_fault_type
FOREIGN KEY (fault_id)
REFERENCES fault_type(fault_id)
ON DELETE CASCADE;

ALTER TABLE fault_type_tool
ADD CONSTRAINT fk_fault_type_tool_tool
FOREIGN KEY (tool_id)
REFERENCES tool(tool_id)
ON DELETE CASCADE;


-- 3. Verify all constraints
SELECT
    table_name,
    constraint_name,
    constraint_type,
    status,
    validated
FROM user_constraints
WHERE table_name IN (
    'VEHICLE_MODEL',
    'FAULT_TYPE',
    'TOOL',
    'VEHICLE',
    'FAULT_EVENT',
    'FAULT_TYPE_TOOL'
)
ORDER BY table_name, constraint_type;


-- 4. Check foreign-key delete rules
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


-- 5. Confirm enabled and validated constraints
SELECT
    COUNT(*) AS total_constraints,
    SUM(CASE WHEN status = 'ENABLED' THEN 1 ELSE 0 END)
        AS enabled_constraints,
    SUM(CASE WHEN validated = 'VALIDATED' THEN 1 ELSE 0 END)
        AS validated_constraints
FROM user_constraints
WHERE table_name IN (
    'VEHICLE_MODEL',
    'FAULT_TYPE',
    'TOOL',
    'VEHICLE',
    'FAULT_EVENT',
    'FAULT_TYPE_TOOL'
);
