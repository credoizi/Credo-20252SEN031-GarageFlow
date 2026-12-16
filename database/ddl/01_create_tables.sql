
/*
    Student Name : Bizimana Credo
    ID   : 20252SEN031
    Group        : I
    Project      : GARAGEFLOW - VEHICLE REPAIR MANAGEMENT SYSTEM
*/

-- 1. VEHICLE_MODEL
CREATE TABLE vehicle_model (
    model_id       VARCHAR2(20) NOT NULL,
    vehicle_type   VARCHAR2(30) NOT NULL,
    fuel_type      VARCHAR2(20) NOT NULL,

    CONSTRAINT pk_vehicle_model
        PRIMARY KEY (model_id)
)
TABLESPACE GARAGEFLOW_DATA;


-- 2. FAULT_TYPE
CREATE TABLE fault_type (
    fault_id       VARCHAR2(5) NOT NULL,
    fault_name       VARCHAR2(50) NOT NULL,
    fault_system     VARCHAR2(30) NOT NULL,
    fault_category   VARCHAR2(40) NOT NULL,
    common_mileage   NUMBER(10) NOT NULL,
    typical_season   VARCHAR2(10) NOT NULL,

    CONSTRAINT pk_fault_type
        PRIMARY KEY (fault_id),

    CONSTRAINT ck_fault_type_common_mileage
        CHECK (common_mileage >= 0)
)
TABLESPACE GARAGEFLOW_DATA;


-- 3. TOOL
CREATE TABLE tool (
    tool_id     NUMBER(10) GENERATED ALWAYS AS IDENTITY,
    tool_name   VARCHAR2(100) NOT NULL,

    CONSTRAINT pk_tool
        PRIMARY KEY (tool_id),

    CONSTRAINT uq_tool_tool_name
        UNIQUE (tool_name)
)
TABLESPACE GARAGEFLOW_DATA;


-- 4. VEHICLE
CREATE TABLE vehicle (
    vehicle_id      VARCHAR2(25) NOT NULL,
    model_id        VARCHAR2(20) NOT NULL,
    owner_type      VARCHAR2(60) NOT NULL,
    primary_route   VARCHAR2(60) NOT NULL,

    CONSTRAINT pk_vehicle
        PRIMARY KEY (vehicle_id),

    CONSTRAINT fk_vehicle_vehicle_model
        FOREIGN KEY (model_id)
        REFERENCES vehicle_model(model_id)
)
TABLESPACE GARAGEFLOW_DATA;


-- 5. FAULT_EVENT
CREATE TABLE fault_event (
    event_id              VARCHAR2(20) NOT NULL,
    vehicle_id            VARCHAR2(25) NOT NULL,
    fault_id            VARCHAR2(5) NOT NULL,
    occurrence_date       DATE NOT NULL,
    mileage_at_fault      NUMBER(10) NOT NULL,
    severity              NUMBER(1) NOT NULL,
    difficulty            NUMBER(1) NOT NULL,
    is_compound           NUMBER(1) NOT NULL,
    temperature_celsius   NUMBER(6,2),
    pressure_kpa          NUMBER(7,2),
    engine_rpm            NUMBER(7,2),

    CONSTRAINT pk_fault_event
        PRIMARY KEY (event_id),

    CONSTRAINT fk_fault_event_vehicle
        FOREIGN KEY (vehicle_id)
        REFERENCES vehicle(vehicle_id),

    CONSTRAINT fk_fault_event_fault_type
        FOREIGN KEY (fault_id)
        REFERENCES fault_type(fault_id),

    CONSTRAINT ck_fault_event_mileage
        CHECK (mileage_at_fault >= 0),

    CONSTRAINT ck_fault_event_severity
        CHECK (severity BETWEEN 1 AND 5),

    CONSTRAINT ck_fault_event_difficulty
        CHECK (difficulty BETWEEN 1 AND 5),

    CONSTRAINT ck_fault_event_is_compound
        CHECK (is_compound IN (0, 1))
)
TABLESPACE GARAGEFLOW_DATA;


-- 6. FAULT_TYPE_TOOL
CREATE TABLE fault_type_tool (
    fault_id   VARCHAR2(5) NOT NULL,
    tool_id      NUMBER(10) NOT NULL,

    CONSTRAINT pk_fault_type_tool
        PRIMARY KEY (fault_id, tool_id),

    CONSTRAINT fk_fault_type_tool_fault_type
        FOREIGN KEY (fault_id)
        REFERENCES fault_type(fault_id),

    CONSTRAINT fk_fault_type_tool_tool
        FOREIGN KEY (tool_id)
        REFERENCES tool(tool_id)
)
TABLESPACE GARAGEFLOW_DATA;
