# SQL Trace and TKPROF

A: update the severity of a single fault event. B: update up to 50 fault events in one SQL statement. Both transactions roll back business changes and preserve only their test audit entries.

## Quick method - SQL*Plus, no Python

Run these commands on the Windows PC with the Oracle database and TKPROF installed. Open CMD in the actual repository's trace folder.

    cd /d "D:\PL final\trace"
    where tkprof
    sqlplus credo_admin@//localhost:1521/I_20252SEN031_CREDO_GF_DB

Use your actual host, port and service if different from the existing SQL Developer connection. Oracle prompts for your password. Paste the downloaded Phase VI trace folder here first if needed. When SQL> appears:

    @00_trace_and_format.sql

This runs both transactions and uses SQL*Plus HOST to format each generated .trc file into transaction_A.txt and transaction_B.txt. The two transactions have separate trace identifiers but share one SQL*Plus session; repeated independent trials can be run using the manual method below. Confirm that both text files exist and are real TKPROF outputs. If HOST or connection setup is unavailable, use the manual method.

## Manual method - SQL Developer and CMD

Run 01_transaction_A.sql and 02_transaction_B.sql in separate fresh CREDO_ADMIN sessions with no uncommitted work (F5). Save the row counts and each TRACE_FILE value. In CMD on the Oracle host, format the actual .trc paths:

    tkprof "FULL_PATH_TO_A.trc" "D:\PL final\trace\transaction_A.txt" sys=yes aggregate=yes
    tkprof "FULL_PATH_TO_B.trc" "D:\PL final\trace\transaction_B.txt" sys=yes aggregate=yes

Replace each FULL_PATH... with the trace path printed by Oracle. If tkprof is not on PATH, locate tkprof.exe in the Oracle home's bin directory and invoke it by full path. Do not commit raw traces or credentials.

## Compare

The two actual formatted outputs and measured [comparison](comparison.md) are included. They were generated on 16 December 2026. A recorded one target UPDATE, while B recorded two executions of 50 rows each. Use the instructions below if repeating the measurements.

Keep both actual formatted text files in trace/. Find the OVERALL TOTALS FOR ALL NON-RECURSIVE STATEMENTS and OVERALL TOTALS FOR ALL RECURSIVE STATEMENTS sections. Record the Parse, Execute and Fetch counts, CPU seconds and elapsed seconds for both, in comparison.md. Explain the measured difference, taking account of the different number of rows, cache state and trigger/audit overhead. Do not invent figures. If Python is available, the optional compare_tkprof.py extracts these totals; otherwise fill them manually or provide both outputs for comparison.

If an individual trace script fails, roll back, disable SQL trace, clear the test date, and close that connection. The simulated date must not remain active for normal operations.
