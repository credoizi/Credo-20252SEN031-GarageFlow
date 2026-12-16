
/*
    Student Name : Bizimana Credo
    ID   : 20252SEN031
    Group        : I
    Project      : GARAGEFLOW - VEHICLE REPAIR MANAGEMENT SYSTEM
*/

-- 1. Index on VEHICLE foreign key
CREATE INDEX idx_vehicle_model_id
ON vehicle(model_id)
TABLESPACE GARAGEFLOW_DATA;


-- 2. Index on FAULT_EVENT vehicle foreign key
CREATE INDEX idx_fault_event_vehicle_id
ON fault_event(vehicle_id)
TABLESPACE GARAGEFLOW_DATA;

-- 3. Index on FAULT_EVENT fault foreign key
CREATE INDEX idx_fault_event_fault_id
ON fault_event(fault_id)
TABLESPACE GARAGEFLOW_DATA;

-- 4. Index on FAULT_TYPE_TOOL fault foreign key
CREATE INDEX idx_fault_type_tool_fault_id
ON fault_type_tool(fault_id)
TABLESPACE GARAGEFLOW_DATA;

-- 5. Index on FAULT_TYPE_TOOL tool foreign key
CREATE INDEX idx_fault_type_tool_tool_id
ON fault_type_tool(tool_id)
TABLESPACE GARAGEFLOW_DATA;

-- 6. Composite index for fault and date searches
CREATE INDEX idx_fault_event_fault_date
ON fault_event(fault_id, occurrence_date)
TABLESPACE GARAGEFLOW_DATA;

-- 7. Function-based index for fault-name searches
CREATE INDEX idx_fault_type_upper_name
ON fault_type(UPPER(fault_name))
TABLESPACE GARAGEFLOW_DATA;


-- 8. Display created indexes
SELECT
    index_name,
    table_name,
    uniqueness,
    status,
    tablespace_name
FROM user_indexes
WHERE table_name IN (
    'VEHICLE',
    'FAULT_EVENT',
    'FAULT_TYPE_TOOL',
    'FAULT_TYPE'
)
ORDER BY table_name, index_name;


-- 9. Display indexed columns
SELECT
    index_name,
    table_name,
    column_name,
    column_position
FROM user_ind_columns
WHERE table_name IN (
    'VEHICLE',
    'FAULT_EVENT',
    'FAULT_TYPE_TOOL',
    'FAULT_TYPE'
)
ORDER BY table_name, index_name, column_position;
