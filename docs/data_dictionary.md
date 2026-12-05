# Data Dictionary – GarageFlow (Phase II)

GarageFlow – Vehicle Repair Management System · Bizimana Credo · 20252SEN031

6 tables. **Required** = must have a value. **Unique** = no two rows can have the same value (for a two-column key, the pair is unique). Data types are added in Phase IV.

**Relationships:** one model has many vehicles · one vehicle has many fault events · one fault type has many fault events · fault types and tools are many-to-many, linked by FAULT_TYPE_TOOL.

## 1. VEHICLE_MODEL (19 rows)
A model of vehicle. Its details are the same for every vehicle of that model.

| Column | Meaning | Required | Unique | Key |
|---|---|---|---|---|
| model_code | Model code, e.g. HD_K5 | Yes | Yes | PK |
| model_name | Model name, e.g. Heavy cargo truck - Series A | Yes | Yes | |
| manufacturer_code | Anonymized manufacturer code, e.g. MANUF_11 | Yes | No | |
| vehicle_type | Type of vehicle, e.g. heavy truck | Yes | No | |
| fuel_type | Diesel, petrol, plug-in hybrid or electric | Yes | No | |

## 2. VEHICLE (936 rows)
One vehicle of the fleet.

| Column | Meaning | Required | Unique | Key |
|---|---|---|---|---|
| vehicle_id | Vehicle code, e.g. V0001 | Yes | Yes | PK |
| model_code | Model of the vehicle | Yes | No | FK → VEHICLE_MODEL |
| owner_category | Kind of owner, e.g. cold-chain logistics company | Yes | No | |
| purchase_date | Date the vehicle was bought | Yes | No | |
| current_mileage | Mileage on the odometer | Yes | No | |
| annual_mileage | Average distance driven per year | Yes | No | |
| vehicle_status | Normal, needs servicing, minor fault, excellent or under repair | Yes | No | |
| primary_scenario | Main use, e.g. cold-chain transport | Yes | No | |
| primary_route | Main route type, e.g. urban-rural fringe | Yes | No | |
| insurance_company | Anonymized insurer code, e.g. INSUR_C | Yes | No | |
| insurance_type | Basic or comprehensive cover | Yes | No | |
| insurance_expiry | Date the insurance ends | Yes | No | |
| last_maintenance_date | Date of the last maintenance | Yes | No | |
| next_maintenance_mileage | Mileage at which the next maintenance is due | Yes | No | |
| entry_year | Year the vehicle entered the fleet | Yes | No | |
| exit_year | Year the vehicle left the fleet (empty if still in service) | No | No | |

## 3. FAULT_TYPE (35 rows)
A kind of fault, identified by a code.

| Column | Meaning | Required | Unique | Key |
|---|---|---|---|---|
| fault_code | Fault code, e.g. F03 | Yes | Yes | PK |
| fault_name | Name, e.g. engine lacks power | Yes | Yes | |
| fault_system | Vehicle system, e.g. powertrain | Yes | No | |
| fault_category | Sub-category inside the system, e.g. combustion system | Yes | No | |
| common_mileage | Mileage at which this fault usually appears | Yes | No | |
| typical_season | Season in which it usually appears: summer or winter | Yes | No | |

## 4. TOOL (33 rows)
A tool or instrument used to diagnose or repair faults.

| Column | Meaning | Required | Unique | Key |
|---|---|---|---|---|
| tool_id | Identifier of the tool | Yes | Yes | PK |
| tool_name | Name, e.g. diagnostic scanner | Yes | Yes | |

## 5. FAULT_TYPE_TOOL (65 rows)
Linking table: which tools a fault type needs (1 to 3 tools per fault type).

| Column | Meaning | Required | Unique | Key |
|---|---|---|---|---|
| fault_code | The fault type | Yes | Yes (with tool_id) | PK, FK → FAULT_TYPE |
| tool_id | The tool needed | Yes | Yes (with fault_code) | PK, FK → TOOL |

## 6. FAULT_EVENT (29,431 rows)
One fault that happened on one vehicle on one date. This is the repair record of GarageFlow.

| Column | Meaning | Required | Unique | Key |
|---|---|---|---|---|
| event_id | Event code, e.g. EVT_000000 | Yes | Yes | PK |
| vehicle_id | Vehicle on which the fault happened | Yes | No | FK → VEHICLE |
| fault_code | Type of fault | Yes | No | FK → FAULT_TYPE |
| occurrence_date | Date of the fault | Yes | No | |
| mileage_at_fault | Vehicle mileage at the fault | Yes | No | |
| severity | Seriousness from 1 (slight) to 5 (extreme) | Yes | No | |
| difficulty | Repair difficulty from 1 (easy) to 5 (very hard) | Yes | No | |
| is_compound | 1 if several faults happened together, otherwise 0 | Yes | No | |
| temperature_celsius | Engine temperature reading | No | No | |
| pressure_kpa | Pressure reading | No | No | |
| engine_rpm | Engine speed reading | No | No | |
