# Phase VI - Performance comparison

Transaction A updates the severity of one fault event using its primary key. Transaction B updates up to 50 fault events in a single statement. The scripts use a controlled allowed date and roll back the business changes. The compound trigger checks the rule once per statement and logs the number of affected rows.

Source: transaction_A.txt and transaction_B.txt, actual Oracle 21c TKPROF output formatted on 16 December 2026. A contains one execution of the target UPDATE; B contains two executions, affecting 50 rows each (100 row updates in total, not necessarily 100 distinct rows).

## Non-recursive SQL: all statements

| Call | A count | A CPU (s) | A elapsed (s) | B count | B CPU (s) | B elapsed (s) |
|---|---|---|---|---|---|---|
| Parse | 5 | 0.00 | 0.10 | 7 | 0.08 | 0.19 |
| Execute | 6 | 0.00 | 0.08 | 9 | 0.07 | 0.09 |
| Fetch | 0 | 0.00 | 0.00 | 0 | 0.00 | 0.00 |
| Total | 11 | 0.00 | 0.18 | 16 | 0.15 | 0.29 |

## Recursive SQL: all statements

| Call | A count | A CPU (s) | A elapsed (s) | B count | B CPU (s) | B elapsed (s) |
|---|---|---|---|---|---|---|
| Parse | 12 | 0.00 | 0.05 | 19 | 0.01 | 0.18 |
| Execute | 12 | 0.00 | 0.12 | 36 | 0.02 | 0.37 |
| Fetch | 8 | 0.00 | 0.00 | 89 | 0.01 | 0.11 |
| Total | 32 | 0.00 | 0.18 | 144 | 0.05 | 0.67 |

## Target UPDATE only

| Metric | A | B |
|---|---|---|
| Executions | 1 | 2 |
| Rows affected | 1 | 100 (50 per execution) |
| UPDATE CPU total (s) | 0.00 | 0.11 |
| UPDATE elapsed total (s) | 0.13 | 0.24 |
| UPDATE execute elapsed (s) | 0.03 | 0.05 |
| Physical disk reads | 0 | 0 |
| Consistent reads (query) | 4 | 44 |
| Current-mode reads | 2 | 106 |

## Interpretation and recommendation

A ran a primary-key index unique scan. B used a row-limited batch, and its plan shows 50 rows per execution. B did more total work, including more recursive calls, but processed far more rows. Both had zero physical disk reads. The recorded UPDATE execution time per row was lower in B, although the small rounded timings and different execution counts make this an illustrative comparison, not a controlled speed benchmark.

The compound trigger supports batch updates with one rule check per statement and aggregates row counts. Keep the existing primary-key index and set-based batch approach. Repeat both tests using equal workloads, fresh trace files and similar cache conditions to measure performance reliably. Inspect recursive SQL if audit overhead becomes an issue.

All totals above are copied from the TKPROF total rows. Reported 0.00 seconds is rounded, not proof of no CPU use. Non-recursive and recursive elapsed times may overlap and should not be added.
