# Phase VI — Advanced Programming and Auditing

**Student:** Dorcas Izabayo · **ID:** 28870 · **Group:** B (Tuesday)  
**Project:** CutWise Project · **PDB:** `b_28870_dorcas_cutwise_db`

This phase applies the assignment's date rule to all 13 Phase IV business tables: the four benchmark tables and nine CutWise workshop tables. Holiday-calendar DML is role-protected and audited but is not weekday-blocked; the audit table is excluded from its own triggers. The employee role has no DML on the calendar or audit table. A separate audit-only trigger records holiday-calendar changes.

## Start here

| Need | Location |
|---|---|
| Answers to all eight report questions | [`docs/phase6_report.pdf`](docs/phase6_report.pdf) · [editable report source](docs/phase6_report.md) |
| Holiday calendar and audit tables | [`plsql/triggers/01_phase6_tables.sql`](plsql/triggers/01_phase6_tables.sql) |
| Date policy function and test-only session override | [`plsql/triggers/02_fn_is_restricted_day.sql`](plsql/triggers/02_fn_is_restricted_day.sql), [`plsql/packages/`](plsql/packages/) |
| DML guards: 12 simple business triggers and one compound trigger | [`plsql/triggers/03_simple_dml_guards.sql`](plsql/triggers/03_simple_dml_guards.sql), [`plsql/triggers/04_material_roll_compound.sql`](plsql/triggers/04_material_roll_compound.sql) |
| Roles and grants | [`security/01_roles_and_grants.sql`](security/01_roles_and_grants.sql) |
| Audit and holiday queries | [`queries/`](queries/) |
| Date, DML, injection, privilege, and compile tests | [`tests/`](tests/) |
| SQL Trace and TKPROF workflow | [`trace/README.md`](trace/README.md) |
| Real PDB execution screenshots | [`screenshots/README.md`](screenshots/README.md) |

## Rule and audit behavior

- `fn_is_restricted_day(date)` returns 1 for Monday–Friday or for a date present in `HOLIDAYS`; it returns 0 for a non-holiday Saturday or Sunday. ISO-week arithmetic makes weekdays independent of NLS territory settings.
- The trigger policy checks the database session's current policy date. The holiday table stores one exact calendar date per row. Calendar administrators should load verified dates for the next month; [`queries/02_upcoming_month_holidays.sql`](queries/02_upcoming_month_holidays.sql) uses the first day of the next month inclusive and the first day of the following month exclusive. `ADD_MONTHS` handles December/January and leap years without special cases. Past holiday rows may remain; the function compares only the exact date being checked.
- Every guarded SQL statement receives an ALLOWED or DENIED policy audit entry. It includes the database session user, timestamp, policy date, table, operation, and result. The result describes the date-policy decision; an independent constraint failure after an allowed decision does not turn that policy result into DENIED.
- `pkg_phase6_audit.p_write` is an autonomous transaction. A denied audit row commits before the trigger raises `-20622`, so the caller's rollback cannot erase it. Audit failure stops the data change (fail closed).
- The simple statement triggers log the policy outcome before the target statement proceeds. The compound `MATERIAL_ROLL` trigger shares the operation and audit key across timing sections, counts affected rows, then updates the audit row after the statement. This gives a statement-level audit count without a row-level trigger querying a mutating table or session-global package state.
- `HOLIDAYS` is a protected calendar maintained by `CUTWISE_HOLIDAY_ADMIN_ROLE`; `PHASE6_AUDIT_LOG` is append-only through the package and read-only to auditor roles. Employees can read the calendar but cannot edit it or read/alter audit records.
- `HOLIDAYS` DML is separately recorded by `trg_p6_holidays_audit`; calendar changes are controlled by the holiday-admin role rather than blocked by the employee date rule.

## Testing dates without changing the host clock

The rule function accepts a date. `pkg_phase6_policy` also has a session-only date override so the DML triggers can be tested on a normal weekday. The tests simulate a Monday, a non-holiday Saturday, and a Saturday/Sunday stored as a test holiday. Only the schema owner can call the override package; no employee or read-only role is granted EXECUTE. The override is cleared after each test and fixture DML is rolled back. Autonomous audit evidence remains.

## Run order

Complete Phase IV first. Connect as `DORCAS_ADMIN` to `B_28870_DORCAS_CUTWISE_DB` and run each object script once:

1. `plsql/triggers/01_phase6_tables.sql`
2. `plsql/packages/01_pkg_phase6_policy_spec.sql`
3. `plsql/packages/02_pkg_phase6_policy_body.sql`
4. `plsql/triggers/02_fn_is_restricted_day.sql`
5. `plsql/packages/03_pkg_phase6_audit_spec.sql`
6. `plsql/packages/04_pkg_phase6_audit_body.sql`
7. `plsql/triggers/03_simple_dml_guards.sql`
8. `plsql/triggers/04_material_roll_compound.sql`
9. `plsql/triggers/05_holiday_calendar_audit.sql`
10. As a security administrator, run `security/01_roles_and_grants.sql` once. Grant roles to named, existing users separately; no user passwords or assumed account names are included.
11. Run `tests/04_compile_check.sql`, then `tests/00_phase6_function_tests.sql`, `tests/01_phase6_dml_audit_tests.sql`, and `tests/02_sql_injection_test.sql` as the schema owner. Run `tests/03_readonly_privilege_test.sql` while connected as a user with only `CUTWISE_READONLY_ROLE`.

For trace evidence, follow [`trace/README.md`](trace/README.md) after the test objects compile. Trace fixtures are explicitly marked `P6TRACE`, committed only to make them available to two sessions, and removed by `99_trace_fixture_cleanup.sql`.

## Evidence status

Executed in Oracle AI Database 26ai Free, PDB `B_28870_DORCAS_CUTWISE_DB`, on 2026-12-13. All 19 Phase VI function, package, and trigger entries compiled VALID; date policy, guarded DML and audit persistence, SQL-injection, and read-only privilege checks produced the recorded results in [`tests/results/`](tests/results/). The temporary read-only test account was removed after the privilege check. Batch creation and cutting workflow trace/TKPROF outputs are in [`trace/`](trace/). Eight genuine PNG captures of the database results are in [`screenshots/`](screenshots/).
