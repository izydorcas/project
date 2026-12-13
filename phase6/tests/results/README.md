# Phase VI Oracle test results

These SQL*Plus spool files were captured from Oracle AI Database 26ai Free, PDB `B_28870_DORCAS_CUTWISE_DB`, on 2026-12-13. They are observed database output, not expected-output fixtures.

- `phase6_compile_results.txt`: no compiler errors; all 19 entries VALID.
- `phase6_function_results.txt`: weekday and configured holiday dates restricted; non-holiday weekend allowed.
- `phase6_dml_audit_results.txt`: weekday INSERT/UPDATE/DELETE denied; weekend INSERT allowed; holiday INSERT denied; audit rows survive fixture rollback and compound trigger reports one affected row.
- `phase6_audit_rows.txt`: persisted ALLOWED/DENIED events with user, timestamp, table, operation, policy date, and affected-row count.
- `phase6_injection_results.txt`: SQL-looking value treated as a literal.
- `phase6_readonly_privilege_results.txt`: temporary read-only user receives ORA-41900 on UPDATE. The test user was removed after capture.

PNG evidence is in [`../../screenshots/`](../../screenshots/).
