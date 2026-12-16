# GarageFlow - Data Dictionary

Bizimana Credo | 20252SEN031 | Group I

The final model matches the six business tables in database/ddl/01_create_tables.sql and the cascading foreign keys added by 02_constraints.sql. Phase VI adds calendar and audit tables separately. The counts are obtained live using database/tests/10_validation.sql; the dataset counts are not claimed as loaded row counts.

## VEHICLE_MODEL

| Column | Oracle type | Nullable | Key or constraint |
|---|---|---|---|
| model_id | VARCHAR2(20) | No | PK |
| vehicle_type | VARCHAR2(30) | No | |
| fuel_type | VARCHAR2(20) | No | |

Stores catalog details shared by each model.

## VEHICLE

| Column | Oracle type | Nullable | Key or constraint |
|---|---|---|---|
| vehicle_id | VARCHAR2(25) | No | PK |
| model_id | VARCHAR2(20) | No | FK to VEHICLE_MODEL.model_id, NO ACTION |
| owner_type | VARCHAR2(60) | No | |
| primary_route | VARCHAR2(60) | No | |

Stores the vehicles and their model, owner category and route. The current DDL requires every vehicle to have a model.

## FAULT_TYPE

| Column | Oracle type | Nullable | Key or constraint |
|---|---|---|---|
| fault_id | VARCHAR2(5) | No | PK; maps from source fault_code |
| fault_name | VARCHAR2(50) | No | |
| fault_system | VARCHAR2(30) | No | |
| fault_category | VARCHAR2(40) | No | |
| common_mileage | NUMBER(10) | No | CHECK >= 0 |
| typical_season | VARCHAR2(10) | No | |

Stores the fault catalog once per fault ID.

## FAULT_EVENT

| Column | Oracle type | Nullable | Key or constraint |
|---|---|---|---|
| event_id | VARCHAR2(20) | No | PK |
| vehicle_id | VARCHAR2(25) | No | FK to VEHICLE, NO ACTION |
| fault_id | VARCHAR2(5) | No | FK to FAULT_TYPE, NO ACTION |
| occurrence_date | DATE | No | |
| mileage_at_fault | NUMBER(10) | No | CHECK >= 0 |
| severity | NUMBER(1) | No | CHECK BETWEEN 1 AND 5 |
| difficulty | NUMBER(1) | No | CHECK BETWEEN 1 AND 5 |
| is_compound | NUMBER(1) | No | CHECK IN (0,1) |
| temperature_celsius | NUMBER(6,2) | Yes | |
| pressure_kpa | NUMBER(7,2) | Yes | |
| engine_rpm | NUMBER(7,2) | Yes | |

One recorded fault for one vehicle. Sensor readings are optional. The final model intentionally omits unused trend and descriptive fields from the raw file.

## TOOL

| Column | Oracle type | Nullable | Key or constraint |
|---|---|---|---|
| tool_id | NUMBER(10) | No | PK, GENERATED ALWAYS AS IDENTITY |
| tool_name | VARCHAR2(100) | No | UNIQUE |

Stores a single row for each unique diagnostic or repair tool.

## FAULT_TYPE_TOOL

| Column | Oracle type | Nullable | Key or constraint |
|---|---|---|---|
| fault_id | VARCHAR2(5) | No | PK member, FK to FAULT_TYPE ON DELETE CASCADE |
| tool_id | NUMBER(10) | No | PK member, FK to TOOL ON DELETE CASCADE |

The composite primary key (fault_id, tool_id) prevents duplicate fault/tool pairs and resolves the many-to-many relationship.

## Relationship summary

- VEHICLE_MODEL 1 : 0..* VEHICLE, mandatory model for a vehicle.
- VEHICLE 1 : 0..* FAULT_EVENT, mandatory vehicle for an event.
- FAULT_TYPE 1 : 0..* FAULT_EVENT, mandatory fault type for an event.
- FAULT_TYPE and TOOL each have 1 : 0..* FAULT_TYPE_TOOL links. Deleting a parent cascades only into the junction records; an event's parent is protected by NO ACTION.

## Other implementation objects

STG_FAULT_EVENTS has the 33 original CSV fields as text (VARCHAR2(4000)); it is a staging table, not a normalized business entity. HOLIDAYS stores calendar dates and names. GF_AUDIT_LOG stores user, timestamp, effective date, table, operation, result, reason, affected rows and test status. See [Phase VI audit DDL](../../plsql/triggers/01_create_audit_tables.sql) for their exact technical columns and [final ERD](erd.png) for the six business tables.
