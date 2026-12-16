
/*
    Student Name : Bizimana Credo
    ID   : 20252SEN031
    Group        : I
    Project      : GARAGEFLOW - VEHICLE REPAIR MANAGEMENT SYSTEM
*/

CREATE TABLE stg_fault_events (
    event_id                    VARCHAR2(4000),
    vehicle_id                  VARCHAR2(4000),
    model_id                    VARCHAR2(4000),
    vehicle_type                VARCHAR2(4000),
    fuel_type                   VARCHAR2(4000),
    fault_code                  VARCHAR2(4000),
    fault_system                VARCHAR2(4000),
    fault_category              VARCHAR2(4000),
    fault_name                  VARCHAR2(4000),
    fault_description_raw       VARCHAR2(4000),
    occurrence_date             VARCHAR2(4000),
    mileage_at_fault            VARCHAR2(4000),
    severity                    VARCHAR2(4000),
    difficulty                  VARCHAR2(4000),
    common_mileage              VARCHAR2(4000),
    typical_season              VARCHAR2(4000),
    required_tool               VARCHAR2(4000),
    related_faults              VARCHAR2(4000),
    is_compound                 VARCHAR2(4000),
    vehicle_age_at_fault        VARCHAR2(4000),
    temperature_celsius         VARCHAR2(4000),
    pressure_kpa                VARCHAR2(4000),
    engine_rpm                  VARCHAR2(4000),
    temp_trend_1h               VARCHAR2(4000),
    temp_trend_24h              VARCHAR2(4000),
    pressure_trend_1h           VARCHAR2(4000),
    rpm_variance                VARCHAR2(4000),
    mileage_ratio               VARCHAR2(4000),
    age_mileage_interaction     VARCHAR2(4000),
    seasonal_risk_score         VARCHAR2(4000),
    system_degradation_index    VARCHAR2(4000),
    owner_type                  VARCHAR2(4000),
    primary_route               VARCHAR2(4000)
)
TABLESPACE GARAGEFLOW_DATA;


-- Check that the staging table was created
SELECT table_name
FROM user_tables
WHERE table_name = 'STG_FAULT_EVENTS';


-- Check the staging table columns
SELECT
    column_id,
    column_name,
    data_type,
    data_length
FROM user_tab_columns
WHERE table_name = 'STG_FAULT_EVENTS'
ORDER BY column_id;


-- Check the number of imported records
SELECT COUNT(*) AS total_staging_records
FROM stg_fault_events;


SELECT COUNT(*) AS total_records
FROM stg_fault_events;