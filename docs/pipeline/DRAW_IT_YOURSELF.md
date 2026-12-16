# Data pipeline - draw.io guide

The Phase VII instructions require you to draw the diagram yourself. Do not submit a generated replacement.
Use diagrams.net, eight rectangles and arrows. Open https://app.diagrams.net/, choose a blank diagram and landscape canvas. Make two rows of four boxes with readable text. Connect row 1 left to right, down from box 4 to box 5, then row 2 right to left (or use one straight vertical sequence). Use the following eight labels and short lines:

1. DATA SOURCE (Phase 0 / II)
   Mendeley Data, Zheng 2026
   CC BY 4.0; DOI 10.17632/r98g7g6k5t.1
   data/raw/fault_events.csv: 29,431 rows, 33 fields
   data/raw/vehicle_fleet.csv: 936 rows, 20 fields

2. QUALITY CHECK & DESIGN (II)
   0 duplicate IDs; 1,447 missing sensor values per sensor
   23,542 multi-tool rows; Chinese text
   UNF to 1NF to 2NF to 3NF
   ERD + data dictionary

3. ORACLE DATABASE (III)
   I_20252SEN031_CREDO_GF_DB
   CREDO_ADMIN
   GARAGEFLOW_DATA / IDX / TEMP

4. CLEAN & LOAD (IV)
   English working CSV to STG_FAULT_EVENTS
   TRIM, standardize, validate dates/numbers
   Split required_tool; six normalized tables

5. BUSINESS LOGIC (V)
   Procedures and functions
   PKG_GARAGEFLOW, cursor
   DENSE_RANK, ROW_NUMBER and LAG analyses

6. RULES & SECURITY (VI)
   Weekday/holiday triggers
   GF_AUDIT_LOG; ALLOWED/DENIED
   Employee and viewer roles; safe SQL lookup

7. INNOVATION (VII)
   Windows PowerShell form + SQL*Plus
   Employee reads live fault history
   Calls PR_UPDATE_FAULT_SEVERITY

8. FINAL RESULTS (VII)
   Vehicle fault history and severity
   Fault frequency and inspection decisions
   Denied update and audit evidence

Keep the diagram editable in draw.io. File > Export as > PNG; save the image to docs/pipeline/data_pipeline.png. Save the editable draw.io file as data_pipeline.drawio (optional, useful for defence). Insert your own PNG on slide 9 of the presentation. Check the final output at presentation size.

For Phase I: verify your published shared link opens the real business process, not an ERD. If possible, redraw the existing process into lanes Customer, Receptionist, Mechanic and Cashier; correct the duplicate "Brings vehicle to garage" receptionist activity to "Receive vehicle." Mark record operations and create a share link with public view access. The existing Phase I PDF is kept as historical evidence.
