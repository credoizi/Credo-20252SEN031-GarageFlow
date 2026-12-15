# Data Dictionary – GarageFlow (Phase IV)

GarageFlow – Vehicle Repair Management System · Bizimana Credo · 20252SEN031

This extends the Phase II dictionary. The final ERD is `erd.png` (source: `erd.dot`). Phase II had 6 tables; **MECHANIC** was added in Phase IV (demonstration data) so that the design has an optional relationship that uses ON DELETE SET NULL, and so that Phase V can assign work to mechanics.

## 1. The 7 tables

| Table | Rows | What it stores |
|---|---|---|
| VEHICLE_MODEL | 19 | One row per vehicle model (19 models) |
| VEHICLE | 936 | One row per vehicle of the fleet (936 vehicles) |
| FAULT_TYPE | 35 | One row per kind of fault (35 fault codes) |
| TOOL | 33 | One row per tool or instrument used to diagnose or repair faults (33 tools). |
| FAULT_TYPE_TOOL | 65 | Junction table |
| MECHANIC | 8 | Stores the garage mechanics who handle fault events (8 demonstration rows; the dataset has no mechanic data). |
| FAULT_EVENT | 29,431 | One row per fault that happened on one vehicle on one date (29,431 events). This is the repair record of GarageFlow. |

## 2. Table definitions

Every data type was chosen from the real data (longest text, largest number, decimals). NOT NULL constraints are named `nn_<table>_<column>`; all other constraint names follow the convention `pk_`, `fk_`, `uq_`, `ck_`.

### 2.1 VEHICLE_MODEL

**Purpose:** Stores one row per vehicle model (19 models): the details that are the same for every vehicle of that model.

**Normalization (3NF):** VEHICLE_MODEL exists to remove a transitive dependency: vehicle → model_code → model_name, manufacturer, type and fuel. In Phase II I tested it on all 936 vehicles: each model code has exactly one name, manufacturer, type and fuel. Every other column depends only on model_code, so the table is in 3NF.

**Keys:** Natural key `model_code` (e.g. HD_K5): it is short, unique, never changes and is already the code used in the data, so a surrogate key would add nothing. `model_name` must also be unique (19 models, 19 names).

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| model_code | VARCHAR2(12) | No | PK | Short model code from the data (e.g. HD_K5); identifies the model and is the target of VEHICLE.model_code. |
| model_name | VARCHAR2(60) | No | NOT NULL, UQ | Readable model name; two models never share a name, so UQ stops duplicate model entries. |
| manufacturer_code | VARCHAR2(10) | No | NOT NULL | Anonymized manufacturer code (e.g. MANUF_11); kept as text because real company names are hidden in the dataset. |
| vehicle_type | VARCHAR2(30) | No | NOT NULL | Kind of vehicle (heavy truck, bus…); it depends on the model, so it is stored here and not in VEHICLE. |
| fuel_type | VARCHAR2(20) | No | NOT NULL, CK IN ('Diesel','Petrol','Plug-in hybrid','Electric') | Fuel of the model; the CHECK allows only the four fuels present in the data and blocks typing mistakes. |

### 2.2 VEHICLE

**Purpose:** Stores one row per vehicle of the fleet (936 vehicles): its purchase, mileage, insurance, maintenance and service life.

**Normalization (3NF):** VEHICLE is in 3NF: every column depends only on vehicle_id. Model details moved to VEHICLE_MODEL (transitive dependency). The broad owner type was left out because it is always the same for an owner category (it would be a transitive dependency); only owner_category is kept. In Phase II I tested the other column pairs and found no other dependency between non-key columns.

**Keys:** Natural key `vehicle_id` (V0001…): it is the identifier used in the fleet file, unique and stable. No other column is unique by itself.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| vehicle_id | VARCHAR2(10) | No | PK | Vehicle code (e.g. V0001); identifies the vehicle and is referenced by FAULT_EVENT. |
| model_code | VARCHAR2(12) | No | NOT NULL, FK → VEHICLE_MODEL | Model of the vehicle; mandatory because every vehicle has a model. |
| owner_category | VARCHAR2(60) | No | NOT NULL | Kind of organization that owns the vehicle (e.g. cold-chain logistics company). |
| purchase_date | DATE | No | NOT NULL | Date the vehicle was bought; starts the vehicle history. |
| current_mileage | NUMBER(7) | No | NOT NULL, CK >= 0 | Odometer reading; the CHECK blocks negative mileage. |
| annual_mileage | NUMBER(10,2) | No | NOT NULL, CK > 0 | Average distance driven per year; 2 decimals are enough (the raw file has 12); must be above zero. |
| vehicle_status | VARCHAR2(20) | No | NOT NULL, DEFAULT 'Normal', CK IN ('Normal','Needs servicing','Minor fault','Excellent','Under repair') | Current condition of the vehicle; DEFAULT gives new vehicles the normal status; CHECK allows only the five known statuses. |
| primary_scenario | VARCHAR2(40) | No | NOT NULL | Main use of the vehicle (e.g. cold-chain transport). |
| primary_route | VARCHAR2(50) | No | NOT NULL | Main route type (e.g. urban-rural fringe); one value per vehicle. |
| insurance_company | VARCHAR2(10) | No | NOT NULL | Anonymized insurer code (e.g. INSUR_C). |
| insurance_type | VARCHAR2(25) | No | NOT NULL, CK IN ('Basic cover','Comprehensive cover') | Basic or comprehensive cover; CHECK allows only those two values. |
| insurance_expiry | DATE | No | NOT NULL | Date the insurance ends; used to find vehicles with expired cover. |
| last_maintenance_date | DATE | No | NOT NULL | Date of the last maintenance. |
| next_maintenance_mileage | NUMBER(7) | No | NOT NULL, CK > current_mileage | Mileage at which maintenance is due; table-level CHECK: it must be above the current mileage. |
| entry_year | NUMBER(4) | No | NOT NULL, CK BETWEEN 2000 AND 2100 | Year the vehicle entered the fleet; CHECK blocks impossible years. |
| exit_year | NUMBER(4) | Yes | CK exit_year >= entry_year | Year the vehicle left the fleet; optional (empty = still in service); cannot be earlier than entry_year. |

### 2.3 FAULT_TYPE

**Purpose:** Stores one row per kind of fault (35 fault codes): its name, system, category and typical mileage and season.

**Normalization (3NF):** FAULT_TYPE exists to remove a transitive dependency: event → fault_code → name, system, category, typical mileage, season. In Phase II I tested it: each fault code has exactly one value for each of these columns, and no two non-key columns depend on each other (one category appears in two systems, so category does not determine system). The table is in 3NF.

**Keys:** Natural key `fault_code` (F03…): short, unique, stable, and it is the code already used by the data. `fault_name` must also be unique (35 codes, 35 names).

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| fault_code | VARCHAR2(5) | No | PK | Fault code (e.g. F03); identifies the kind of fault. |
| fault_name | VARCHAR2(60) | No | NOT NULL, UQ | Name of the fault (e.g. engine lacks power); UQ because no two fault types share a name. |
| fault_system | VARCHAR2(30) | No | NOT NULL | Vehicle system where the fault happens (e.g. powertrain); used to group reports. |
| fault_category | VARCHAR2(40) | No | NOT NULL | Sub-category inside the system (e.g. combustion system). |
| common_mileage | NUMBER(7) | No | NOT NULL, CK > 0 | Mileage at which this fault usually appears; must be above zero. |
| typical_season | VARCHAR2(10) | No | NOT NULL, CK IN ('Summer','Winter') | Season in which the fault usually appears; CHECK allows only the two seasons in the data. |

### 2.4 TOOL

**Purpose:** Stores one row per tool or instrument used to diagnose or repair faults (33 tools).

**Normalization (3NF):** TOOL exists because `required_tool` held a list of several tools in one cell (a repeating group, 1NF). Each tool is now one row. The table has only a key and a name, so it is in 3NF.

**Keys:** Surrogate key `tool_id` (identity): tool names are long text and could be corrected later, so a number is safer as the key. `tool_name` is unique so the same tool is never stored twice.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| tool_id | NUMBER(10) | No | PK (identity) | Automatic number that identifies the tool; used by FAULT_TYPE_TOOL. |
| tool_name | VARCHAR2(60) | No | NOT NULL, UQ | Name of the tool (e.g. diagnostic scanner); UQ avoids duplicate tools. |

### 2.5 FAULT_TYPE_TOOL

**Purpose:** Junction table: which tools a fault type needs (65 pairs). One fault type needs 1 to 3 tools and one tool serves many fault types.

**Normalization (3NF):** Created to resolve the many-to-many relationship between FAULT_TYPE and TOOL (and the tool list of the 1NF step). It has only its two key columns, so it is in 3NF.

**Keys:** Composite primary key (`fault_code`, `tool_id`): the pair is already unique, so no extra surrogate key is needed and the same tool cannot be linked twice to one fault type.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| fault_code | VARCHAR2(5) | No | PK, FK → FAULT_TYPE | Fault type that needs the tool; part of the composite key. |
| tool_id | NUMBER(10) | No | PK, FK → TOOL | Tool that is needed; part of the composite key. |

### 2.6 MECHANIC

**Purpose:** Stores the garage mechanics who handle fault events (8 demonstration rows; the dataset has no mechanic data).

**Normalization (3NF):** Added in Phase IV so that the design has an optional relationship (SET NULL) and so that Phase V can assign work. Every column depends only on mechanic_id, so it is in 3NF. The rows are demonstration data created for the project, not real people.

**Keys:** Surrogate key `mechanic_id` (identity): there is no natural unique code in the data. `mechanic_name` is unique so the same mechanic is not entered twice.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| mechanic_id | NUMBER(10) | No | PK (identity) | Automatic number that identifies the mechanic. |
| mechanic_name | VARCHAR2(60) | No | NOT NULL, UQ | Name of the mechanic; UQ avoids duplicates. Demonstration names are used. |
| hire_date | DATE | No | NOT NULL, DEFAULT SYSDATE | Date the mechanic joined; DEFAULT fills today when nothing is given. |
| status | VARCHAR2(10) | No | NOT NULL, DEFAULT 'ACTIVE', CK IN ('ACTIVE','INACTIVE') | Whether the mechanic works now; DEFAULT is ACTIVE; CHECK allows only the two values. |

### 2.7 FAULT_EVENT

**Purpose:** Stores one row per fault that happened on one vehicle on one date (29,431 events). This is the repair record of GarageFlow.

**Normalization (3NF):** FAULT_EVENT is in 3NF: every column depends only on event_id. The tool list was moved to FAULT_TYPE_TOOL (repeating group). Vehicle details (vehicle → model, owner) and fault details (fault code → name, system, category) were moved to their own tables (transitive dependencies). In Phase II I checked that no two non-key columns depend on each other.

**Keys:** Natural key `event_id` (EVT_000000…): it is the unique identifier already given in the data. No other column combination is unique (14 pairs of events share the same vehicle, fault and date but have different details).

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| event_id | VARCHAR2(12) | No | PK | Event code (e.g. EVT_000000); identifies the fault event. |
| vehicle_id | VARCHAR2(10) | No | NOT NULL, FK → VEHICLE | Vehicle on which the fault happened; mandatory because an event cannot exist without a vehicle. |
| fault_code | VARCHAR2(5) | No | NOT NULL, FK → FAULT_TYPE | Kind of fault; mandatory. |
| occurrence_date | DATE | No | NOT NULL, CK >= DATE '2017-01-01' | Date of the fault; CHECK blocks dates before the first vehicle purchase (2017). |
| mileage_at_fault | NUMBER(7) | No | NOT NULL, CK >= 0 | Vehicle mileage when the fault happened; cannot be negative. |
| severity | NUMBER(1) | No | NOT NULL, CK BETWEEN 1 AND 5 | How serious the fault is (1 slight to 5 extreme). |
| difficulty | NUMBER(1) | No | NOT NULL, CK BETWEEN 1 AND 5 | How hard the repair is (1 easy to 5 very hard). |
| is_compound | NUMBER(1) | No | NOT NULL, DEFAULT 0, CK IN (0,1) | 1 if several faults happened together; DEFAULT 0 for a single fault. |
| temperature_celsius | NUMBER(5,1) | Yes | CK BETWEEN 0 AND 200 | Engine temperature reading; optional because 1,447 readings are missing in the data. |
| pressure_kpa | NUMBER(6,2) | Yes | CK >= 0 | Pressure reading; optional (missing in the data); cannot be negative. |
| engine_rpm | NUMBER(6,1) | Yes | CK >= 0 | Engine speed reading; optional (missing in the data); cannot be negative. |
| mechanic_id | NUMBER(10) | Yes | FK → MECHANIC (optional) | Mechanic assigned to the event; optional, because an event may not be assigned yet. Demonstration assignment. |

## 3. Referential actions: the Oracle rules

| Rule | Oracle support | What happens when the parent changes | When and why to apply it |
|---|---|---|---|
| ON DELETE CASCADE | Supported | When the parent row is deleted, Oracle deletes all its child rows automatically. | Use it when the child row means nothing without its parent, for example a link row between a fault type and a tool. Do not use it for history that must be kept. |
| ON DELETE SET NULL | Supported (the FK column must be nullable) | The parent row is deleted and the foreign key column of its children becomes NULL; the child rows stay. | Use it when the child can live without the parent, for example a fault event whose mechanic has left the garage. |
| NO ACTION / RESTRICT | NO ACTION is Oracle's default (no clause written). The RESTRICT keyword is not supported in Oracle. | Oracle refuses to delete the parent while child rows exist and shows error ORA-02292. | Use it to protect records that must never be lost, for example a vehicle that has repair history. |
| ON UPDATE CASCADE | Not supported in Oracle | Nothing: Oracle will not copy a changed parent key to its children. | Not available, so keys must be stable. See section 5. |

## 4. Foreign-key decision table

| Foreign key name | Child table | Parent table | Rule chosen | Why this rule |
|---|---|---|---|---|
| fk_vehicle_vehicle_model | VEHICLE | VEHICLE_MODEL | NO ACTION | A model cannot be deleted while vehicles still use it; this protects the fleet records. |
| fk_fault_event_vehicle | FAULT_EVENT | VEHICLE | NO ACTION | Repair history must never be lost, so a vehicle with fault events cannot be deleted. |
| fk_fault_event_fault_type | FAULT_EVENT | FAULT_TYPE | NO ACTION | A fault type used by events cannot be deleted; the events would lose their meaning. |
| fk_fault_event_mechanic | FAULT_EVENT | MECHANIC | ON DELETE SET NULL | When a mechanic leaves, the events stay on record and become unassigned. |
| fk_fault_type_tool_fault_type | FAULT_TYPE_TOOL | FAULT_TYPE | ON DELETE CASCADE | A tool link cannot exist without its fault type, so the links are deleted with it. |
| fk_fault_type_tool_tool | FAULT_TYPE_TOOL | TOOL | ON DELETE CASCADE | A tool link cannot exist without its tool, so the links are deleted with it. |

All three rules are demonstrated in `database/tests/09_cascade_tests.sql`: CASCADE (deleting a tool deletes its links), SET NULL (deleting a mechanic keeps the events and sets mechanic_id to NULL) and NO ACTION (deleting a used model, vehicle or fault type is rejected).

## 5. How key updates are handled without ON UPDATE CASCADE

Oracle cannot change a parent key and update the children automatically. In GarageFlow the keys are natural codes from the data (V0001, F03, EVT_000000) or automatic numbers, and they are never changed. If a key ever had to change, I would do it inside one transaction: insert a new parent row with the new key, update the child rows to point to it, then delete the old parent row. The delete rules above protect the data while this is done.

## 6. Indexes (all stored in tablespace gflow_idx)

| Index | Table | Columns | Why |
|---|---|---|---|
| idx_vehicle_model_code | VEHICLE | (model_code) | Foreign key fk_vehicle_vehicle_model: speeds up joins to VEHICLE_MODEL and parent deletes. |
| idx_fault_event_vehicle_date | FAULT_EVENT | (vehicle_id, occurrence_date) | Composite index. Its first column covers the foreign key fk_fault_event_vehicle, and the second speeds up "events of a vehicle in a date range", the most common search. |
| idx_fault_event_fault_code | FAULT_EVENT | (fault_code) | Foreign key fk_fault_event_fault_type: joins to FAULT_TYPE and reports per fault type. |
| idx_fault_event_mechanic_id | FAULT_EVENT | (mechanic_id) | Foreign key fk_fault_event_mechanic: needed so ON DELETE SET NULL does not scan the whole table. |
| idx_fault_type_tool_tool_id | FAULT_TYPE_TOOL | (tool_id) | Foreign key fk_fault_type_tool_tool: the primary key index only starts with fault_code, so tool_id needs its own index (also for ON DELETE CASCADE). |
| idx_fault_event_year | FAULT_EVENT | (EXTRACT(YEAR FROM occurrence_date)) | Function-based index: speeds up yearly reports that filter or group on the year of the event. |

The primary key and unique constraints already create their own unique indexes (`pk_*` and `uq_*`). The execution plan before and after an index is in `queries/execution_plan.sql`.

## 7. Views

| View | Type | What it is for |
|---|---|---|
| vw_fault_event_report | Reporting (joins 5 tables) | One readable list of fault events with model, fault name, system and mechanic. |
| vw_fault_summary_by_system | Summary (GROUP BY) | Number of events and average severity and difficulty for each vehicle system. |
| vw_vehicle_fault_summary | Summary (GROUP BY) | Number of events, last fault date and maximum severity for each vehicle. |
| vw_fault_type_tools | Reporting (LISTAGG) | The tools needed by each fault type in one line. |
| vw_vehicle_directory | Protected (WITH READ ONLY) | A look-up list of vehicles. I used WITH READ ONLY because staff only need to read it, so nobody can change vehicles through the view. |

## 8. Data notes

- The data was loaded from the English copies in `data/translated/`, which contain the same rows as `data/raw/`.
- MECHANIC rows and the mechanic assigned to each event are demonstration data created for the project; the dataset has no mechanic data. Events whose number ends in 0 are left unassigned (NULL) on purpose.
- Fields not loaded (calculated or repeated values) are listed in `normalization.md`, section 5.
