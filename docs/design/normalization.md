# GarageFlow - Normalization (UNF to 3NF)

Bizimana Credo | 20252SEN031 | Group I

## UNF: Original data

The raw fault-events CSV contains 29,431 events and 33 columns according to the dataset card. Vehicle details, model details and fault descriptions are repeated in the event rows. The required_tool field can contain several tools separated by semicolons. The raw data uses fault_code; the normalized database stores that code in fault_id.

## 1NF: Atomic data

Each field holds one value. Separate the tool list into individual values, store every unique tool once in TOOL and record unique (fault_id, tool_id) combinations in FAULT_TYPE_TOOL. The related_faults list is not used in the final system; it remains in the raw file. Clean spaces and standardize text in the staging table.

## 2NF: Full dependency

The composite key of FAULT_TYPE_TOOL is (fault_id, tool_id). No tool name or fault description is stored in that table, because each belongs to only one member of the key. The standalone TOOL and FAULT_TYPE tables hold these details. All other business tables use a single-column primary key, so their non-key attributes depend on that key.

## 3NF: Remove transitive dependencies

VEHICLE_MODEL holds vehicle_type and fuel_type for a model. VEHICLE holds owner_type and primary_route for a vehicle and references the model. FAULT_TYPE holds fault_name, system, category, common_mileage and typical_season for a fault ID. FAULT_EVENT holds the vehicle key, fault key, date, severity, difficulty, mileage, compound flag and optional sensor readings. The target design removes copied model and fault details from event rows; each non-key field is intended to depend on its table's key.

## Final relationships

- VEHICLE_MODEL(model_id PK, vehicle_type, fuel_type)
- VEHICLE(vehicle_id PK, model_id FK, owner_type, primary_route)
- FAULT_TYPE(fault_id PK, fault_name, fault_system, fault_category, common_mileage, typical_season)
- FAULT_EVENT(event_id PK, vehicle_id FK, fault_id FK, occurrence_date, mileage_at_fault, severity, difficulty, is_compound, temperature_celsius, pressure_kpa, engine_rpm)
- TOOL(tool_id PK, tool_name UNIQUE)
- FAULT_TYPE_TOOL(fault_id PK/FK, tool_id PK/FK)

The implemented six-table scope records fault diagnosis and history. Billing, mechanics and inventory are not implemented as separate tables. The raw data retains the excluded fields for future work. See [ERD](erd.png), [dictionary](data_dictionary.md) and [DDL](../../database/ddl/01_create_tables.sql).
