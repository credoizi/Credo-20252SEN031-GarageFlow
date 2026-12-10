# Dataset Card — GarageFlow Phase II

## Dataset
**Chinese Vehicle Fleet Fault Association Dataset**  
Contributor: Yu-Jun Zheng  
Version: 1  
Published: 3 June 2026  
Repository: https://data.mendeley.com/datasets/r98g7g6k5t/1  
DOI: https://doi.org/10.17632/r98g7g6k5t.1  
Licence: CC BY 4.0

## File details
- Original raw file (unchanged): `data/raw/fault_events.csv`
- English working copy: `data/processed/fault_events_english.csv`
- Format: CSV
- File size: 8,952,818 bytes (8.54 MiB)
- Data rows: 29,431
- Columns: 33

## Translation note
The source CSV contains Chinese values in vehicle type, fuel type, fault system/category/name, fault descriptions, tool names, owner type, route, and season fields. An English working copy is provided in `data/processed/`. The original file in `data/raw/` is preserved byte-for-byte. The translated copy keeps the same 33 column names and 29,431 records; only text values were translated.

## What one record represents
One row represents one vehicle fault event. A record includes vehicle and model identifiers, a fault code and description, the occurrence date, mileage, severity, difficulty, tools, and additional measurements or calculated indicators.

## Date information
- Earliest `occurrence_date`: 2020-01-10
- Latest `occurrence_date`: 2024-12-31
- The published dataset description says the data covers 2020–2023, but the supplied CSV contains dates in 2024. This discrepancy is recorded for review; the raw file is not changed.

## Data quality checks (raw file; no cleaning performed)
- Total data rows: 29,431
- Total columns: 33
- Exact duplicate rows: 0
- Duplicate `event_id` values: 0
- Missing `related_faults`: 28,098
- Missing `temperature_celsius`: 1,447
- Missing `pressure_kpa`: 1,447
- Missing `engine_rpm`: 1,447
- Missing values in each other column: 0
- Rows where `required_tool` contains multiple semicolon-separated tools: 23,542
- Rows with a non-empty `related_faults` value: 1,333

Missing values are not errors to be silently replaced. They will be handled in the later cleaning/implementation phase if needed.

## Intended use in GarageFlow
The dataset supplies fault reference information and realistic fault-event examples for database design and testing. It is **not** a customer list and does not provide GarageFlow's actual customers, employees, repair orders, invoices or payments. Those operational records must be designed separately.

## Raw-data handling
The file in `data/raw/` is the original source copy and must remain unchanged. Any future cleaning must be performed on a separate working copy. No personal names, phone numbers or customer IDs are present in the listed source columns.
