-- GarageFlow - Vehicle Repair Management System
-- Student: Bizimana Credo | ID: 20252SEN031 | Group: I

-- December 2026 and upcoming January 2027.
-- Rwanda Presidential Order No. 54 of 2017 (24 February 2017), articles 3-4.
-- https://rwandalii.org/akn/rw/act/po/2017/54/eng%402017-03-13
-- Owner must review official announcements and add new dates monthly.
MERGE INTO holidays h
USING (
    SELECT DATE '2026-12-25' holiday_date, 'Christmas Day' holiday_name FROM dual UNION ALL
    SELECT DATE '2026-12-26', 'Boxing Day' FROM dual UNION ALL
    SELECT DATE '2026-12-28', 'Boxing Day observed' FROM dual UNION ALL
    SELECT DATE '2027-01-01', 'New Year''s Day' FROM dual UNION ALL
    SELECT DATE '2027-01-02', 'Day after New Year''s Day' FROM dual UNION ALL
    SELECT DATE '2027-01-04', 'Day after New Year''s Day observed' FROM dual
) s ON (h.holiday_date=s.holiday_date)
WHEN NOT MATCHED THEN INSERT(holiday_date,holiday_name)
VALUES(s.holiday_date,s.holiday_name);
COMMIT;
SELECT holiday_date,holiday_name FROM holidays ORDER BY holiday_date;
