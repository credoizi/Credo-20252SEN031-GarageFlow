# Dataset Card – GarageFlow

## 1. Source

| Item | Detail |
|---|---|
| Name | Chinese Vehicle Fleet Fault Association Dataset (Version 1) |
| Author | Yu-Jun Zheng, Hangzhou Normal University |
| Source link | https://data.mendeley.com/datasets/r98g7g6k5t/1 |
| DOI | 10.17632/r98g7g6k5t.1 |
| Licence | CC BY 4.0 (educational use allowed; credit to the author required) |
| Format | Two CSV files (text, UTF-8) |
| Date collected (downloaded) | 16 November 2026 |
| Period covered | Vehicles bought January 2017 to December 2024; fault events 10 January 2020 to 31 December 2024 |
| Personal data | None: no names, phone numbers, ID numbers, plate numbers or VINs. Manufacturers and insurers are anonymized codes |

**Citation (APA):** Zheng, Y.-J. (2026). *Chinese Vehicle Fleet Fault Association Dataset* (Version 1) [Data set]. Mendeley Data. https://doi.org/10.17632/r98g7g6k5t.1

## 2. Files, size and what one record is

| File | Records | Columns | One record is… |
|---|---|---|---|
| `raw/vehicle_fleet.csv` | 936 | 20 | one vehicle |
| `raw/fault_events.csv` | 29,431 | 33 | one fault that happened on one vehicle on one date |

Both files in `raw/` are exactly as downloaded and are never edited. Cleaning happens in Phase IV.

## 3. Data quality report (counts only, nothing fixed)

| # | Check | Count |
|---|---|---|
| 1 | Missing values in the vehicle file | `exit_year`: 769 of 936 (vehicle still in service) |
| 2 | Missing values in the events file | `related_faults`: 28,098 (no related fault); `temperature_celsius`, `pressure_kpa`, `engine_rpm`: 1,447 each |
| 3 | Duplicate rows / duplicate IDs | 0 / 0 in both files |
| 4 | Dates stored as text | 4 columns (`purchase_date`, `insurance_expiry`, `last_maintenance_date`, `occurrence_date`); 0 values unreadable |
| 5 | `vehicle_id` written differently in the two files | 29,431 of 29,431 events do not match a fleet ID directly (`V0001` vs `HD_K5_000`) |
| 6 | Several values in one cell | `required_tool`: 23,542 events (33 different tools); `related_faults`: 838 events |
| 7 | Vehicle details repeated in every event | 4 columns (`model_id`, `vehicle_type`, `fuel_type`, `owner_type`) × 29,431 events = 117,724 cells |
| 8 | Fault details repeated in every event | 6 columns repeat the same values for each of the 35 fault codes |
| 9 | Model details repeated in every vehicle row | 4 columns repeat the same values for each of the 19 models (936 rows) |
| 10 | Severity stored twice | The description starts with a severity word, with the same 5 counts as `severity` (5,421 / 9,069 / 9,949 / 4,467 / 525) |
| 11 | Same idea, different scale | `owner_type` has 4 values in the vehicle file and 20 in the events file |
| 12 | Mileage does not make sense | 399 events have `mileage_at_fault` above the vehicle's `current_mileage` |
| 13 | Dates do not make sense | 19 vehicles have `last_maintenance_date` before `purchase_date`; 78 vehicles have `entry_year` after the purchase year |
| 14 | Status does not make sense | 167 vehicles have an `exit_year` but still show an operating status (10 "under repair") |
| 15 | Expired insurance | All 936 `insurance_expiry` dates are in 2025, before the download date |
| 16 | Text in Chinese | 7 of 20 vehicle columns; 10 of 33 event columns |
| 17 | Values out of range | `severity` or `difficulty` outside 1 to 5: 0; `mileage_at_fault` equal to 0: 0; extra spaces: 0 |

Negative numbers in `temp_trend_1h`, `temp_trend_24h` and `pressure_trend_1h` are normal (they show change over time), so they are not counted as problems.

## 4. How the two files link

| File | Example `vehicle_id` |
|---|---|
| vehicle_fleet.csv | `V0001` (letter V + number N) |
| fault_events.csv | `HD_K5_000` (model code + `_` + N − 1, with 3 digits) |

Rule: `fault_events.vehicle_id = vehicle_fleet.model_id + '_' + (N − 1 as 3 digits)`.
I tested it: it matches all 29,431 events and all 936 vehicles, and no fault is dated before its vehicle was bought.

## 5. English working copy and scope

The source CSV files are retained unchanged. Phase IV used a translated English fault-events CSV in SQL Developer. The original working file `fault_events_english.csv` must be copied from the student's PC to `data/processed/` before a new database can reproduce the same load. This repository audit did not find the English copy or translation map; do not claim they are committed until they are added. The final six-table design uses the event-file identifiers and selected fields; the fleet file is retained for research, not imported into separate fleet tables.

Dataset source documentation describes a 2020–2023 collection period, while the CSV quality report includes event dates in 2024. Preserve the source dates and document this difference.

