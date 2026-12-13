# SQL Trace and TKPROF

Two transactions are provided for comparison: a batch creation (`01_trace_batch_creation.sql`) and a cutting workflow that records a cut, consumes stock, and may create an offcut/alert (`02_trace_cut_workflow.sql`). Both run in separate sessions with SQL Trace waits and binds enabled, then roll their business changes back. The setup and cleanup scripts create only rows labeled `P6TRACE` and retain the autonomous audit evidence.

## Run sequence

1. Connect as `DORCAS_ADMIN` to the project PDB and run `00_trace_fixture_setup.sql` once.
2. In session A, run `01_trace_batch_creation.sql`. In a separate session B, run `02_trace_cut_workflow.sql`.
3. Each script prints the server trace path from `V$DIAG_INFO`. The captured raw files are `FREE_ora_3005_P6_BATCH_CREATE.trc` and `FREE_ora_3028_P6_CUT_WORKFLOW.trc`.
4. TKPROF output is saved in `results/batch_creation.tkprof.txt` and `results/cutting_workflow.tkprof.txt`.
5. The measured comparison is recorded in `docs/phase6_report.md`. Counts and times sum each statement's TKPROF Parse/Execute/Fetch lines; elapsed and CPU are rounded to hundredths of a second. These small fixture runs are evidence of behavior, not a production performance benchmark.
6. Run `99_trace_fixture_cleanup.sql` after preserving the output.

Run the calendar query before loading the next month, using only verified official dates. Trace paths are server-side and may require a DBA to retrieve them. Do not include database passwords in commands or repository files. The `.trc` and TKPROF files here are captured from the actual Phase VI Oracle sessions; matching screenshots are in [`../screenshots/`](../screenshots/).
