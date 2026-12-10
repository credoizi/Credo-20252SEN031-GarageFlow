# GarageFlow Phase II — Normalization (English examples)

## 1. Understand the source data (UNF)

The original dataset has one row for each vehicle fault event. Some columns contain more than one value in a cell. For example, `required_tool` can list several tools separated by semicolons, and `related_faults` can list several fault codes. This is not suitable for a properly organized relational database because one cell should hold one value.

The following are three real records from the translated working copy `data/processed/fault_events_english.csv` (the original source file is kept unchanged in `data/raw/`).

| event_id | vehicle_id | model_id | vehicle_type | fuel_type | fault_code | fault_name | occurrence_date | required_tool |
|---|---|---|---|---|---|---|---|---|
| EVT_000000 | LC_DF_538 | LC_DF | Light truck | Diesel | F03 | Insufficient engine power | 2024-04-15 | Diagnostic scanner; Borescope; Smoke meter |
| EVT_000001 | EV_Cargo_V3_325 | EV_Cargo_V3 | Electric truck | Electric | F47 | EGR valve fault | 2023-08-19 | Diagnostic scanner; Cleaning fluid |
| EVT_000002 | MV_DN_579 | MV_DN | Medium truck | Diesel | F20 | CAN communication fault | 2020-06-14 | Network analyzer; Oscilloscope |

**Problem:** the `required_tool` field contains repeating values in a single cell. The same model and fault details are also repeated in many event rows.

## 2. First Normal Form (1NF)

1NF means every cell contains one value only. Keep one row for each fault event, and move each required tool into a separate row in `FAULT_EVENT_TOOL`. Move each related fault code into a separate row in `FAULT_EVENT_RELATED_FAULT`.

Example of the event table after separating the multi-value fields:

| event_id | vehicle_id | fault_code | occurrence_date |
|---|---|---|---|
| EVT_000000 | LC_DF_538 | F03 | 2024-04-15 |
| EVT_000001 | EV_Cargo_V3_325 | F47 | 2023-08-19 |
| EVT_000002 | MV_DN_579 | F20 | 2020-06-14 |

Example of the tool rows created from those same records:

| event_id | tool_name |
|---|---|
| EVT_000000 | Diagnostic scanner |
| EVT_000000 | Borescope |
| EVT_000000 | Smoke meter |
| EVT_000001 | Diagnostic scanner |
| EVT_000001 | Cleaning fluid |
| EVT_000002 | Network analyzer |
| EVT_000002 | Oscilloscope |

**What was removed:** repeating groups were taken out of `required_tool` and `related_faults`. Each row in the child tables now stores one tool or one related fault code.

## 3. Second Normal Form (2NF)

2NF means the table is already in 1NF and every non-key column depends on the whole primary key. The event table has a single-column key (`event_id`), so its event details depend on that whole key. The event-tool link uses a combined key (`event_id`, `tool_id`). Tool names should not be stored repeatedly in that link table; they belong in `TOOL`.

Example of the separate `TOOL` table:

| tool_id | tool_name |
|---|---|
| T001 | Diagnostic scanner |
| T002 | Borescope |
| T003 | Smoke meter |

Example of the `FAULT_EVENT_TOOL` junction table:

| event_id | tool_id |
|---|---|
| EVT_000000 | T001 |
| EVT_000000 | T002 |
| EVT_000000 | T003 |

**What was removed:** tool descriptions are stored once in `TOOL`, rather than being repeated in the event-tool relationship. The junction table stores only the two identifiers that make the relationship.

## 4. Third Normal Form (3NF)

3NF means the table is in 2NF and non-key columns depend on the key, the whole key, and nothing but the key. In the source data, model details depend on `model_id`, vehicle details depend on `vehicle_id`, and fault descriptions depend on `fault_code`. These details should not be repeated in every fault event.

Examples from the translated dataset:

**VEHICLE_MODEL** — `model_id` determines the vehicle type and fuel type.

| model_id | vehicle_type | fuel_type |
|---|---|---|
| LC_DF | Light truck | Diesel |
| EV_Cargo_V3 | Electric truck | Electric |
| MV_DN | Medium truck | Diesel |

**VEHICLE** — `vehicle_id` identifies the model and the vehicle's owner/route information.

| vehicle_id | model_id | owner_type | primary_route |
|---|---|---|---|
| LC_DF_538 | LC_DF | Individual / small logistics company | Urban–rural fringe |
| EV_Cargo_V3_325 | EV_Cargo_V3 | New-energy vehicle logistics fleet | High-frequency urban courier roads |
| MV_DN_579 | MV_DN | Municipal services / rental company | Telecom base-station inspection route |

**FAULT_TYPE** — `fault_code` determines the fault system, category, and name.

| fault_code | fault_system | fault_category | fault_name |
|---|---|---|---|
| F03 | Powertrain system | Combustion system | Insufficient engine power |
| F47 | Emissions system | Exhaust gas recirculation (EGR) | EGR valve fault |
| F20 | Electrical system | Network/communication system | CAN communication fault |

**What was removed:** model, vehicle, and fault-description details were moved to their own tables. This removes transitive dependencies from `FAULT_EVENT` and reduces repeated information.

## 5. Final proposed 3NF tables

1. **VEHICLE_MODEL** (`model_id` PK, vehicle_type, fuel_type)
2. **VEHICLE** (`vehicle_id` PK, `model_id` FK, owner_type, primary_route)
3. **FAULT_TYPE** (`fault_code` PK, fault_system, fault_category, fault_name, common_mileage, typical_season)
4. **FAULT_EVENT** (`event_id` PK, `vehicle_id` FK, `fault_code` FK, occurrence_date, mileage_at_fault, severity, difficulty, fault_description_raw, is_compound, vehicle_age_at_fault, temperature_celsius, pressure_kpa, engine_rpm, temp_trend_1h, temp_trend_24h, pressure_trend_1h, rpm_variance, mileage_ratio, age_mileage_interaction, seasonal_risk_score, system_degradation_index)
5. **TOOL** (`tool_id` PK, tool_name)
6. **FAULT_EVENT_TOOL** (`event_id` PK/FK, `tool_id` PK/FK) — resolves the many-to-many relationship between fault events and tools.
7. **FAULT_EVENT_RELATED_FAULT** (`event_id` PK/FK, `related_fault_code` PK/FK) — links an event to related fault types. `related_fault_code` references `FAULT_TYPE.fault_code`.
