# Phase VI Oracle execution screenshots

These are real PNG desktop captures of SQL*Plus output produced by the Phase VI test and trace runs against PDB `B_28870_DORCAS_CUTWISE_DB` on 2026-12-13. They show observed Oracle results, including the PDB/user identity and test outcomes.

## Compile validation

All 19 function, package, and trigger entries compiled VALID; the compiler error query returned no rows.

![Compile validation in the project PDB](01_compile_validation.png)

## Date policy, DML, and audit

The date tests show weekday restriction, weekend allowance, and configured-holiday restriction. Guarded DML checks show the expected INSERT, UPDATE, and DELETE outcomes. The audit query shows persisted ALLOWED and DENIED events, the session user, policy dates, and compound-trigger row counts.

![Date policy function tests](02_date_policy_tests.png)

![Guarded DML and audit assertions](03_dml_audit_tests.png)

![Persisted audit rows from Oracle](04_audit_log_rows.png)

## Security checks

The SQL-looking input was treated as a literal. The temporary read-only test account received ORA-41900 when it attempted UPDATE; the account was removed after capture.

![SQL injection literal-value test](05_sql_injection_test.png)

![Read-only privilege error](06_readonly_privilege.png)

## SQL Trace and TKPROF

The trace captures include TKPROF metrics for batch creation and the cutting workflow. The complete raw trace and formatted outputs are in [`../trace/`](../trace/).

![Batch creation TKPROF output](07_batch_creation_tkprof.png)

![Cut workflow TKPROF output](08_cut_workflow_tkprof.png)
