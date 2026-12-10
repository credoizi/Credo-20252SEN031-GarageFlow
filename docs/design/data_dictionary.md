# GarageFlow Phase II — Logical Data Dictionary

This dictionary describes the proposed **3NF (Third Normal Form)** , `data/processed/fault_events_english.csv`.


**Important:** This is a logical data dictionary. Oracle data types, column sizes, and implementation details will be selected in Phase IV.

## 1. VEHICLE_MODEL

Stores each vehicle model once, instead of repeating its model details for every fault event.

| Column | Meaning | Key | Required? | Unique? |
|---|---|---|---|---|
| `model_id` | Identifier of the vehicle model | PK | Yes | Yes |
| `vehicle_type` | General type of vehicle, such as light truck or electric truck | — | Yes | No |
| `fuel_type` | Fuel or energy type, such as diesel or electric | — | Yes | No |

## 2. VEHICLE

Stores each vehicle and the model and usage information associated with it.

| Column | Meaning | Key | Required? | Unique? |
|---|---|---|---|---|
| `vehicle_id` | Identifier of an individual vehicle | PK | Yes | Yes |
| `model_id` | Model assigned to this vehicle | FK → `VEHICLE_MODEL.model_id` | Yes | No |
| `owner_type` | Category describing the vehicle owner or operator | — | Yes | No |
| `primary_route` | Main route or operating-area category for the vehicle | — | Yes | No |

## 3. FAULT_TYPE

Stores descriptive information about a fault code. The same fault description is stored once even when the fault occurs many times.

| Column | Meaning | Key | Required? | Unique? |
|---|---|---|---|---|
| `fault_code` | Code identifying a type of vehicle fault | PK | Yes | Yes |
| `fault_system` | Main vehicle system affected by the fault | — | Yes | No |
| `fault_category` | More specific category of the fault | — | Yes | No |
| `fault_name` | Short name of the fault | — | Yes | No |
| `common_mileage` | Mileage commonly associated with this fault type | — | Yes | No |
| `typical_season` | Season commonly associated with this fault type | — | Yes | No |

## 4. FAULT_EVENT

Stores each recorded occasion when a vehicle experiences a fault. It connects a vehicle to the main fault type and stores event-specific details and measurements.

| Column | Meaning | Key | Required? | Unique? |
|---|---|---|---|---|
| `event_id` | Unique identifier for one recorded fault event | PK | Yes | Yes |
| `vehicle_id` | Vehicle that experienced the fault | FK → `VEHICLE.vehicle_id` | Yes | No |
| `fault_code` | Main fault recorded for this event | FK → `FAULT_TYPE.fault_code` | Yes | No |
| `occurrence_date` | Date on which the fault occurred | — | Yes | No |
| `mileage_at_fault` | Vehicle mileage when the fault occurred | — | Yes | No |
| `severity` | Severity level or score recorded for the fault | — | Yes | No |
| `difficulty` | Difficulty level or score associated with the fault | — | Yes | No |
| `fault_description_raw` | Text description of the fault; retained as the event description | — | Yes | No |
| `is_compound` | Indicates whether the event is marked as a compound fault | — | Yes | No |
| `vehicle_age_at_fault` | Age of the vehicle when the fault occurred | — | Yes | No |
| `temperature_celsius` | Temperature measurement recorded for the event | — | No; nullable | No |
| `pressure_kpa` | Pressure measurement recorded for the event | — | No; nullable | No |
| `engine_rpm` | Engine speed measurement in revolutions per minute | — | No; nullable | No |
| `temp_trend_1h` | Temperature trend indicator over one hour | — | Yes | No |
| `temp_trend_24h` | Temperature trend indicator over 24 hours | — | Yes | No |
| `pressure_trend_1h` | Pressure trend indicator over one hour | — | Yes | No |
| `rpm_variance` | Engine-speed variation indicator | — | Yes | No |
| `mileage_ratio` | Mileage-related ratio supplied by the dataset | — | Yes | No |
| `age_mileage_interaction` | Dataset indicator combining vehicle age and mileage | — | Yes | No |
| `seasonal_risk_score` | Seasonal risk score supplied by the dataset | — | Yes | No |
| `system_degradation_index` | Indicator of vehicle-system degradation | — | Yes | No |

## 5. TOOL

Stores each distinct tool name in English. A tool is stored once even if it is required for many fault events.

| Column | Meaning | Key | Required? | Unique? |
|---|---|---|---|---|
| `tool_id` | Identifier assigned to a tool in the database design | PK | Yes | Yes |
| `tool_name` | English name of the tool | — | Yes | Yes |

## 6. FAULT_EVENT_TOOL

Connects fault events with the tools required for them. This junction table resolves the many-to-many relationship between fault events and tools. The source `required_tool` field can contain several tool names separated by semicolons; Phase IV will split those names into separate rows.

| Column | Meaning | Key | Required? | Unique? |
|---|---|---|---|---|
| `event_id` | Fault event associated with the tool | PK, FK → `FAULT_EVENT.event_id` | Yes | No individually |
| `tool_id` | Tool associated with the fault event | PK, FK → `TOOL.tool_id` | Yes | No individually |

**Composite primary key:** (`event_id`, `tool_id`). The combination must be unique.

## 7. FAULT_EVENT_RELATED_FAULT

Stores additional fault codes related to a fault event. This resolves the list of related fault codes in the source `related_faults` field. Each related code is stored in a separate row and refers to `FAULT_TYPE`.

| Column | Meaning | Key | Required? | Unique? |
|---|---|---|---|---|
| `event_id` | Event that has the related fault | PK, FK → `FAULT_EVENT.event_id` | Yes | No individually |
| `related_fault_code` | Fault code related to the event | PK, FK → `FAULT_TYPE.fault_code` | Yes | No individually |

**Composite primary key:** (`event_id`, `related_fault_code`). The combination must be unique.

## 8. Relationship summary

| Parent table | Child table | Relationship | Meaning |
|---|---|---|---|
| `VEHICLE_MODEL` | `VEHICLE` | One-to-many (1:M) | One model can be assigned to many vehicles; each vehicle has one model. |
| `VEHICLE` | `FAULT_EVENT` | One-to-many (1:M) | One vehicle can have many fault events; each event belongs to one vehicle. |
| `FAULT_TYPE` | `FAULT_EVENT` | One-to-many (1:M) | One fault type can appear in many events; each event has one main fault type. |
| `FAULT_EVENT` | `FAULT_EVENT_TOOL` | One-to-many (1:M) | One event can have multiple tool-association rows. |
| `TOOL` | `FAULT_EVENT_TOOL` | One-to-many (1:M) | One tool can be linked to multiple events. |
| `FAULT_EVENT` | `FAULT_EVENT_RELATED_FAULT` | One-to-many (1:M) | One event can have zero or many related-fault rows. |
| `FAULT_TYPE` | `FAULT_EVENT_RELATED_FAULT` | One-to-many (1:M) | One fault type can be referenced by many related-fault rows. |

## 9. Notes for implementation in Phase IV

- The source `required_tool` field contains multiple tool names in some records. Split it on semicolons and insert one association per tool into `FAULT_EVENT_TOOL`.
- The source `related_faults` field can be empty or contain multiple fault codes. Keep an event with no related codes in `FAULT_EVENT`, but create no related-fault child rows for it.
- `temperature_celsius`, `pressure_kpa`, and `engine_rpm` are nullable because the source contains missing values for these measurements.
- Keep the translated English working copy for loading and demonstrations, but preserve the original downloaded CSV in `data/raw/` as required by the project instructions.
- Confirm the final Oracle column types, sizes, constraints, and any data-validation rules during Phase IV.
