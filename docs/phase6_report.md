# GARAGEFLOW - Advanced Programming and Auditing

Name: Bizimana Credo
ID: 20252SEN031
Group: I
PDB: I_20252SEN031_CREDO_GF_DB

## 1. Holidays

GarageFlow stores public holidays in the HOLIDAYS table. The rule first checks the exact date against this table and then checks whether it is Monday to Friday. The weekday calculation uses ISO weeks, so it does not depend on the database language. Only Saturday and Sunday that are not holidays are allowed.

The upcoming month starts at ADD_MONTHS(TRUNC(today,'MM'),1) and ends just before the start of the following month. In December 2026 this means January 2027. The dates 1, 2 and 4 January are included (4 January is the expected observed day for the Saturday holiday). The current December dates are retained too. When a new month begins, previously loaded holidays still apply, rather than disappearing. The administrator must load and verify new official dates each month, including any announced changes.

## 2. Triggers

Five simple triggers check the rule once before INSERT, UPDATE or DELETE on VEHICLE_MODEL, VEHICLE, FAULT_TYPE, TOOL and FAULT_TYPE_TOOL. The compound trigger protects FAULT_EVENT. Its before-statement section checks the date and logs the attempt, the after-each-row section counts the affected rows, and the after-statement section saves the count. It handles a multi-row update without creating separate audit records for each row. Simple row triggers alone would need separate coordination to collect the count and could cause unnecessary audit writes. A simple statement trigger alone cannot count rows through row timing events.

## 3. Auditing

The GF_AUDIT_LOG table records the actual database session user, timestamp, effective date, table, operation, ALLOWED or DENIED, reason and whether the date was simulated. An autonomous transaction commits the audit entry separately. When a forbidden statement raises ORA-20101, the business change is rejected but the audit record remains. The test also rolls back allowed disposable records and checks that their audit records remain.

The log records the calendar decision for each attempted statement reaching a trigger. ALLOWED does not prove the statement was committed or passed other constraints. A privilege failure may be rejected before a trigger starts; the native Oracle failed-DML audit policy supplements the custom audit log. Owner and SYS are trusted administrators.

## 4. Performance

Transaction A corrects the severity of one fault event. Transaction B corrects up to 50 events in one SQL statement. Both are traced and rolled back. TKPROF is used to compare parse, execute and fetch counts, CPU and elapsed seconds; the recursive totals also include internal audit and trigger work. The design and comparison checklist are included below. Actual counts and timings were not supplied and must be measured with TKPROF on the Oracle host.

## 5. Access control

CREDO_ADMIN owns the database and maintains the calendar and audit. GF_EMPLOYEE_ROLE allows reading the six business tables and modifying VEHICLE and FAULT_EVENT, subject to the calendar rule. GF_VIEWER_ROLE only allows reading the business records. Both roles can use the safe lookup function. The two roles cannot edit holidays or the audit log, run the date simulation package, disable triggers, or create database objects. Separate test accounts demonstrate the permissions.

## 6. SQL injection

SQL injection can occur when user text is joined directly into a dynamic SQL string. GarageFlow uses a static SQL query in FN_GF_FAULT_MATCHES with a typed input parameter. The test passes a normal fault name and a SQL-like string containing a quotation and OR condition. The expected result for the second input is zero because it is searched as a literal value. The input cannot modify the SQL predicate. Any dynamic test statements are fixed developer-authored SQL, not user input.

## 7. Testing date rules

The private package date variable is session-specific. Only the database owner may set it for a controlled test. The tests simulate Tuesday 5 January 2027, Saturday 9 January 2027, and Saturday 2 January 2027 (a public holiday). The server clock is unchanged. The expected results are 21 weekday denials, one holiday denial, and four permitted weekend statements. The test rolls back disposable business rows but keeps audit entries and resets the date. The employee test uses the real current date and cannot use simulation.

## 8. Feedback

The feedback section records troubleshooting reported by the student and identifies the remaining evidence.

## References

Republic of Rwanda. (2017). Presidential Order No. 54 of 2017 (24 February 2017) determining official public holidays, articles 3-4. Official Gazette No. 11, 13 March 2017. https://rwandalii.org/akn/rw/act/po/2017/54/eng%402017-03-13

Oracle. (2021). Oracle Database Security Guide, 21c: Configuring audit policies. https://docs.oracle.com/en/database/oracle/oracle-database/21/dbseg/configuring-audit-policies.html
