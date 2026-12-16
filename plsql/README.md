# GarageFlow – Phase V: PL/SQL Development

**Name:** Bizimana Credo  
**ID:** 20252SEN031  
**Group:** I  
**PDB:** I_20252SEN031_CREDO_GF_DB  
**Schema:** CREDO_ADMIN

## Design questions

### 1. Which business problem does each procedure/function solve, and why use the database?

| Object | Business purpose and parameters |
|---|---|
| fn_valid_severity | Validation: returns 1 for an integer severity 1–5, otherwise 0. IN severity. |
| fn_fault_name | Lookup: returns the name corresponding to an existing fault ID. IN fault ID. |
| fn_vehicle_fault_count | Calculation: counts recorded faults for an existing vehicle, including zero. IN vehicle ID. |
| fn_vehicle_avg_severity | Calculation: returns the average severity (NULL if no events). IN vehicle ID. |
| pr_register_vehicle | Inserts a vehicle and returns the saved ID through an OUT parameter. IN vehicle, model, owner and route. |
| pr_record_fault | Inserts a fault event, validates its required information and returns its ID (OUT). Sensors are optional IN values. |
| pr_update_fault_severity | Corrects an existing event. IN event ID; IN OUT severity receives the new severity and returns the previous value for auditing/review. |
| pr_review_faults | Reviews all faults at or above a supplied severity. Explicit cursor and BULK COLLECT with a configurable batch size; OUT count and total severity. |
| pkg_garageflow.pr_register_with_fault | Registers a new vehicle and its first recorded fault together. IN vehicle and event information; OUT saved event ID. Calls the standalone procedures. |

The functions are called by the procedures, reports (SELECT), or other programs. Putting common validation and relationship checks in the database lets SQL Developer and a future GarageFlow application share the same rules. The package groups the two-part registration workflow and hides its ID-cleaning helper, fn_clean_key.

### 2. How does the code adapt to changes in column types/sizes?

Parameters and local variables representing existing columns use %TYPE. The bulk cursor collection uses its cursor %ROWTYPE. Explicit INSERT column lists avoid relying on column order. Counts use NUMBER. If a database column changes, recompile dependent objects and run the tests. A column rename still requires updating the relevant code; %TYPE cannot fix renames automatically.

### 3. Which values may change and how do we avoid hard-coding them?

Vehicle IDs, model IDs, fault IDs, event dates, mileage, owner and route are inputs, not fixed business data. Severity threshold and bulk batch size are parameters. Severity 1–5 and compound flag 0/1 are fixed Phase IV domain rules; named constants in fn_valid_severity make the scale clear. If the domain changes, update Phase IV constraints, validation function and boundary tests together. No customer or repair transaction values are invented in the business routines.

### 4. Which errors can each routine raise?

| Routine | Expected error or behavior |
|---|---|
| fn_valid_severity | Invalid or NULL severity returns 0; unexpected error -20019. |
| fn_fault_name | Missing/unknown fault ID -20011; unexpected error -20019. |
| fn_vehicle_fault_count | Blank/unknown vehicle -20012; unexpected error -20019. |
| fn_vehicle_avg_severity | Blank/unknown vehicle -20012; no events returns NULL; unexpected error -20019. |
| pr_register_vehicle | Missing required fields -20020; duplicate key -20022; invalid model FK -20023; unexpected error -20029. |
| pr_record_fault | Missing or invalid input -20021; duplicate event -20022; unknown vehicle/fault -20023; unexpected error -20029. |
| pr_update_fault_severity | Invalid input -20021; missing event -20024; unexpected error -20029. |
| pr_review_faults | Invalid threshold/batch size -20025; unexpected fetch/processing error -20029. |
| pkg_garageflow.pr_register_with_fault | Blank IDs -20026; validation/duplicate/FK errors from the called procedures are preserved; unexpected error -20029. |

Predefined exceptions (NO_DATA_FOUND, DUP_VAL_ON_INDEX) and user-defined exceptions (e_invalid_input) produce readable errors via RAISE_APPLICATION_ERROR. FK error ORA-02291 is mapped to a readable message. Unexpected errors are reported, never silently ignored.

### 5. Where does COMMIT belong?

The calling program controls the transaction. The procedures and package do not commit. The package creates a SAVEPOINT before the registration workflow and rolls back to it if either insert fails, preserving earlier caller work. The caller can COMMIT a successful operation or ROLLBACK it. A dedicated transaction test proves failure leaves no new vehicle/event, verifies caller rollback and demonstrates COMMIT using temporary test records, then removes those records. Run it in a fresh worksheet with no uncommitted work.

### 6. What business decision does each window result support?

1. Severity/frequency ranking: DENSE_RANK of fault counts identifies common faults to prioritize training and tools.
2. Latest fault per vehicle: ROW_NUMBER identifies the most recent recorded fault, supporting inspection decisions.
3. Severity change: LAG compares each event with the previous one for the same vehicle; a positive difference indicates increasing severity.
4. Running fault total: SUM OVER accumulates monthly recorded faults to track workload trends.
5. Model/category comparison: RANK ranks models by event count within each vehicle type to prioritize investigation. These are counts, not failure rates; exposure differs.

### 7. How do we prove compilation succeeded?

Run tests/phase_v/01_compile_check.sql. USER_OBJECTS should show VALID for all four functions, four standalone procedures, the package specification and body (10 rows), and USER_ERRORS should contain no compilation errors for those objects. Capture the actual output showing the PDB name.

### 8. Naming convention

Use pr_ for procedures, fn_ for functions, pkg_ for packages, c_ for cursors, e_ for exceptions, p_ for parameters, v_ for local variables, t_ for collection types and k_ for constants. Descriptive consistent names make the code readable and easier to maintain.

## Scope and dependencies

The scripts use the six Phase IV tables VEHICLE_MODEL, VEHICLE, FAULT_TYPE, FAULT_EVENT, TOOL and FAULT_TYPE_TOOL. They assume the later Phase IV SQL names (model_id, owner_type, fault_id) and character source identifiers. No Phase IV tables are dropped, recreated or altered. There is no customer, invoice, or payment table in this six-table implementation, so the PL/SQL focuses on vehicle registration, fault recording and the inspection workload. If the database differs, run 00_preflight.sql and resolve the mismatch before compiling.

## Run order

From a fresh CREDO_ADMIN worksheet connected to the project PDB, run 00_preflight.sql with F5. Resolve reported errors before continuing. Open 00_install.sql **as a saved file** and use F5 to compile the numbered scripts. If relative script execution is not supported by your SQL Developer version, open each 01–10 numbered file individually in the order in the installer. Run tests/phase_v/01_compile_check.sql, tests/phase_v/02_business_tests.sql, tests/phase_v/03_transaction_tests.sql, then the five analytics scripts. Use actual results in the test results file; prepared expected results are not evidence of execution.
