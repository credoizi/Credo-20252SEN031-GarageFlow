# Phase VI - Performance comparison

Transaction A: Single fault-event update using a primary-key lookup.

Transaction B: One bulk SQL update of up to 50 fault-event rows.

Both scripts roll back the business updates and keep the audit entries. The trigger checks the permitted date and the compound trigger counts affected rows.

## Actual TKPROF measurements

The actual formatted files were not available when this repository update was prepared. Run the scripts and formatting commands in README.md; then add transaction_A.txt and transaction_B.txt.

| Metric | A | B |
|---|---|---|
| Parse count and CPU/elapsed seconds | Not yet captured | Not yet captured |
| Execute count and CPU/elapsed seconds | Not yet captured | Not yet captured |
| Fetch count and CPU/elapsed seconds | Not yet captured | Not yet captured |
| Recursive SQL totals | Not yet captured | Not yet captured |

The table is a measurement checklist, not measured results.

## Interpretation

A targets a single primary-key value; B processes multiple rows in one statement. B may do more total work, but grouping updates can reduce per-row statement overhead. The compound trigger does one permission/audit check per statement and collects the affected-row count at statement end. Recursive calls include auditing and dictionary/trigger work. Actual CPU and elapsed time must come from TKPROF to determine which is faster in this run. Repeat under similar conditions before choosing a batch size or making index changes.
