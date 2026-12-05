# Phase II – Normalization (UNF → 1NF → 2NF → 3NF)

GarageFlow – Vehicle Repair Management System · Bizimana Credo · 20252SEN031

**In one minute (say this in class):** the raw data is two flat files. I joined them into one wide record per fault event (UNF). I put the tool list into rows (1NF), moved columns that depend on only part of the key (2NF), and moved columns that depend on other non-key columns into their own tables (3NF). The result is **6 tables**. Joining them back gives exactly the original 29,431 events with every kept field identical to the raw file.

All rows below are **real rows** from `data/raw/`. The raw files are in Chinese; the text values below are translated into English. The raw files are not changed.

## Starting point

Two flat files: `vehicle_fleet.csv` (936 vehicles) and `fault_events.csv` (29,431 fault events). Joining them (link rule in `data/dataset_card.md`) gives one wide record per fault event. That is the **UNF** form.

## 1. UNF

One record = one fault event with its vehicle and fault details (9 of 53 fields shown).

| event_id | vehicle_id | model_id | owner_type | fault_code | fault_name | required_tool | related_faults | occurrence_date |
|---|---|---|---|---|---|---|---|---|
| EVT_000000 | LC_DF_538 | LC_DF | sole trader / small logistics firm | F03 | engine lacks power | diagnostic scanner;borescope;smoke meter |  | 2024-04-15 |
| EVT_000328 | LC_QL_630 | LC_QL | foreign firm / premium service provider | F05 | engine overheating | infrared thermometer;cooling pressure tester | F32 | 2022-08-20 |
| EVT_000022 | HD_T7H_197 | HD_T7H | cold-chain logistics firm | F31 | engine overheating with coolant leak | cooling pressure tester | F05;F32 | 2020-09-22 |
| EVT_029394 | HD_K5_000 | HD_K5 | cold-chain logistics firm | F20 | CAN communication fault | network analyzer;oscilloscope |  | 2020-04-18 |

**Problem:** `required_tool` and `related_faults` hold several values in one cell (a **repeating group**). Vehicle and fault details are repeated in every row.

## 2. 1NF

**Split:** each tool gets its own row, so every cell holds one value. Key: **event_id + tool**. The list `related_faults` is not kept: it is always the same for a given fault code and compound flag (compound F31 → F05;F32, compound F05 → F32, all others empty), so it can be calculated.

**Dependency removed:** repeating group.

EVENT_TOOL (rows for EVT_000000 and EVT_000328):

| event_id | tool | vehicle_id | fault_code | occurrence_date |
|---|---|---|---|---|
| EVT_000000 | diagnostic scanner | LC_DF_538 | F03 | 2024-04-15 |
| EVT_000000 | borescope | LC_DF_538 | F03 | 2024-04-15 |
| EVT_000000 | smoke meter | LC_DF_538 | F03 | 2024-04-15 |
| EVT_000328 | infrared thermometer | LC_QL_630 | F05 | 2022-08-20 |
| EVT_000328 | cooling pressure tester | LC_QL_630 | F05 | 2022-08-20 |

## 3. 2NF

**Split:** `vehicle_id`, `fault_code`, `fault_name` and `occurrence_date` depend only on `event_id`, which is **part** of the key (event_id + tool). They move to EVENT. EVENT_TOOL keeps only the key.

**Dependency removed:** partial dependency.

EVENT:

| event_id | vehicle_id | model_id | fault_code | fault_name | occurrence_date |
|---|---|---|---|---|---|
| EVT_000000 | LC_DF_538 | LC_DF | F03 | engine lacks power | 2024-04-15 |
| EVT_000328 | LC_QL_630 | LC_QL | F05 | engine overheating | 2022-08-20 |
| EVT_000022 | HD_T7H_197 | HD_T7H | F31 | engine overheating with coolant leak | 2020-09-22 |
| EVT_029394 | HD_K5_000 | HD_K5 | F20 | CAN communication fault | 2020-04-18 |

EVENT_TOOL:

| event_id | tool |
|---|---|
| EVT_000000 | diagnostic scanner |
| EVT_000000 | borescope |
| EVT_000000 | smoke meter |
| EVT_000328 | infrared thermometer |
| EVT_000328 | cooling pressure tester |
| EVT_000022 | cooling pressure tester |
| EVT_029394 | network analyzer |
| EVT_029394 | oscilloscope |

## 4. 3NF

**Dependencies removed (transitive):**

| # | Dependency | Result |
|---|---|---|
| 1 | event → vehicle → purchase date, mileage, status | table VEHICLE |
| 2 | vehicle → model → model name, manufacturer, type, fuel | table VEHICLE_MODEL |
| 3 | event → fault code → fault name, system, category, typical mileage, season | table FAULT_TYPE |
| 4 | event → fault code → tools (many tools per type, many types per tool) | tables TOOL and FAULT_TYPE_TOOL |
| 5 | vehicle → owner category → owner type (each of the 20 categories has exactly one of 4 owner types) | owner type not stored; only owner category is kept |

Each one was tested on the whole file (for example, every model code has exactly one name, manufacturer, type and fuel).

**Final tables (real rows).** There are 6 tables. Rows in each: VEHICLE_MODEL 19, VEHICLE 936, FAULT_TYPE 35, TOOL 33, FAULT_TYPE_TOOL 65, FAULT_EVENT 29431.

VEHICLE_MODEL

| model_code | model_name | manufacturer_code | vehicle_type | fuel_type |
|---|---|---|---|---|
| HD_K5 | heavy cargo truck A | MANUF_11 | heavy truck | diesel |
| LC_DF | light truck E | MANUF_02 | light truck | diesel |
| LC_QL | light truck C | MANUF_09 | light truck | diesel |

VEHICLE (6 of 16 columns)

| vehicle_id | model_code | owner_category | purchase_date | current_mileage | vehicle_status |
|---|---|---|---|---|---|
| V0001 | HD_K5 | cold-chain logistics firm | 2020-04-08 | 453937 | normal |
| V0539 | LC_DF | sole trader / small logistics firm | 2020-01-21 | 145085 | excellent |
| V0631 | LC_QL | foreign firm / premium service provider | 2021-11-01 | 81764 | normal |

FAULT_TYPE

| fault_code | fault_name | fault_system | fault_category | common_mileage | typical_season |
|---|---|---|---|---|---|
| F03 | engine lacks power | powertrain | combustion system | 100000 | summer |
| F05 | engine overheating | powertrain | cooling system | 120000 | summer |
| F31 | engine overheating with coolant leak | compound fault | multi-system | 150000 | summer |

TOOL

| tool_id | tool_name |
|---|---|
| 7 | borescope |
| 9 | cooling pressure tester |
| 24 | smoke meter |
| 28 | infrared thermometer |
| 31 | diagnostic scanner |

FAULT_TYPE_TOOL

| fault_code | tool_id |
|---|---|
| F03 | 7 |
| F03 | 24 |
| F03 | 31 |
| F05 | 9 |
| F05 | 28 |

FAULT_EVENT (8 of 11 columns)

| event_id | vehicle_id | fault_code | occurrence_date | mileage_at_fault | severity | difficulty | is_compound |
|---|---|---|---|---|---|---|---|
| EVT_000000 | V0539 | F03 | 2024-04-15 | 107391 | 2 | 2 | 0 |
| EVT_000328 | V0631 | F05 | 2022-08-20 | 23751 | 4 | 3 | 1 |
| EVT_000022 | V0198 | F31 | 2020-09-22 | 2452 | 3 | 2 | 1 |
| EVT_029394 | V0001 | F20 | 2020-04-18 | 3020 | 2 | 2 | 0 |

**Check:** joining the 6 tables back together rebuilds all 29,431 events, and every kept field matches the raw file. The fields that are not kept are explained in section 5.

## 5. Field mapping (every raw field)

Phase IV conversions: dates are text (`YYYY-MM-DD`) → DATE; numbers are text → NUMBER.

### vehicle_fleet.csv

| Raw field | Goes to | Note |
|---|---|---|
| vehicle_id | VEHICLE.vehicle_id | |
| model_id | VEHICLE.model_code, VEHICLE_MODEL.model_code | |
| vehicle_name | VEHICLE_MODEL.model_name | |
| manufacturer | VEHICLE_MODEL.manufacturer_code | |
| vehicle_type | VEHICLE_MODEL.vehicle_type | |
| fuel_type | VEHICLE_MODEL.fuel_type | |
| purchase_date | VEHICLE.purchase_date | text → DATE |
| current_mileage | VEHICLE.current_mileage | text → NUMBER |
| annual_mileage | VEHICLE.annual_mileage | text → NUMBER |
| vehicle_status | VEHICLE.vehicle_status | |
| owner_type | dropped | always the same for an owner category (kept in VEHICLE.owner_category) |
| primary_scenario | VEHICLE.primary_scenario | |
| insurance_type | VEHICLE.insurance_type | |
| insurance_expiry | VEHICLE.insurance_expiry | text → DATE |
| insurance_company | VEHICLE.insurance_company | |
| last_maintenance_date | VEHICLE.last_maintenance_date | text → DATE |
| next_maintenance_mileage | VEHICLE.next_maintenance_mileage | text → NUMBER |
| purchase_year | dropped | calculated from purchase_date |
| entry_year | VEHICLE.entry_year | text → NUMBER |
| exit_year | VEHICLE.exit_year | text → NUMBER; empty = NULL |

### fault_events.csv

| Raw field | Goes to | Note |
|---|---|---|
| event_id | FAULT_EVENT.event_id | |
| vehicle_id | FAULT_EVENT.vehicle_id | convert `HD_K5_000` → `V0001` |
| model_id, vehicle_type, fuel_type | dropped | already in VEHICLE_MODEL |
| fault_code | FAULT_TYPE.fault_code, FAULT_EVENT.fault_code | |
| fault_system | FAULT_TYPE.fault_system | |
| fault_category | FAULT_TYPE.fault_category | |
| fault_name | FAULT_TYPE.fault_name | |
| fault_description_raw | dropped | free-text note; its first word only repeats `severity` |
| occurrence_date | FAULT_EVENT.occurrence_date | text → DATE |
| mileage_at_fault | FAULT_EVENT.mileage_at_fault | text → NUMBER |
| severity | FAULT_EVENT.severity | text → NUMBER |
| difficulty | FAULT_EVENT.difficulty | text → NUMBER |
| common_mileage | FAULT_TYPE.common_mileage | text → NUMBER |
| typical_season | FAULT_TYPE.typical_season | |
| required_tool | TOOL.tool_name, FAULT_TYPE_TOOL | split on `;` |
| is_compound | FAULT_EVENT.is_compound | text → NUMBER (0 or 1) |
| related_faults | dropped | calculated from fault code and is_compound |
| vehicle_age_at_fault | dropped | calculated from dates |
| temperature_celsius, pressure_kpa, engine_rpm | FAULT_EVENT (same names) | text → NUMBER; empty = NULL |
| temp_trend_1h, temp_trend_24h, pressure_trend_1h, rpm_variance | dropped | calculated indicators, not needed |
| mileage_ratio | dropped | calculated: mileage ÷ typical mileage |
| age_mileage_interaction, seasonal_risk_score, system_degradation_index | dropped | calculated indicators, formula not documented |
| owner_type | VEHICLE.owner_category | one value per vehicle |
| primary_route | VEHICLE.primary_route | one value per vehicle |

16 of 53 raw fields are dropped (2 in the vehicle file, 14 in the events file). Nothing is deleted: they stay in `data/raw/`.

## 6. In-class trace: EVT_000000

| Raw value | Ends up in |
|---|---|
| event_id EVT_000000 | FAULT_EVENT.event_id |
| vehicle_id LC_DF_538 | FAULT_EVENT.vehicle_id = V0539 |
| model LC_DF, type light truck, fuel diesel | VEHICLE.model_code, then VEHICLE_MODEL |
| owner sole trader / small logistics firm, route urban-rural fringe | VEHICLE.owner_category, VEHICLE.primary_route |
| fault_code F03 | FAULT_EVENT.fault_code, then FAULT_TYPE |
| name engine lacks power, system powertrain, category combustion system, typical mileage 100000, season summer | FAULT_TYPE |
| date 2024-04-15, mileage 107391, severity 2, difficulty 2, compound 0 | FAULT_EVENT |
| temperature 111.2, pressure 227.02, rpm 2510 | FAULT_EVENT |
| tools diagnostic scanner;borescope;smoke meter | 3 rows in FAULT_TYPE_TOOL (tool ids 7, 24, 31) |
| description "mild: dull engine, black smoke", related faults empty, age 4.23, 8 indicators | dropped (see section 5) |
