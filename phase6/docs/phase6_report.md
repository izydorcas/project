# Phase VI Report — Advanced Programming and Auditing

**Student:** Dorcas Izabayo · **ID:** 28870 · **Group:** B (Tuesday)  
**Project:** CutWise Project · **PDB:** `b_28870_dorcas_cutwise_db`

## Scope

The date policy guards INSERT, UPDATE, and DELETE on all 13 Phase IV business tables. Weekdays (Monday–Friday) and configured public holidays are denied; non-holiday weekend changes are allowed. `HOLIDAYS` is not weekday-guarded so calendar maintenance remains possible; a separate simple trigger audits calendar edits. `PHASE6_AUDIT_LOG` is excluded from its own triggers. Operational fixture rows are marked `P6 TEST` or `P6TRACE`; the public UCI benchmark is not used as workshop material data.

## 1. Holidays: next month and calendar boundaries

`HOLIDAYS` stores one normalized DATE and a verified holiday label. The holiday administrator loads the official dates for the next calendar month; the report query selects dates from the first of next month inclusive to the first of the following month exclusive. `ADD_MONTHS` advances from the current month, so December rolls into January and leap-year February needs no special branch. The enforcement function compares the date being checked to an exact stored date; when that date becomes today, it is denied even if the row was entered earlier. The function does not invent holiday dates. `HOLIDAYS` starts empty until an administrator verifies the calendar.

## 2. Triggers and the compound trigger

Twelve statement-level simple triggers guard 12 business tables; the compound trigger guards `MATERIAL_ROLL`. A separate simple after-statement trigger audits holiday-calendar maintenance without applying the employee date restriction. The compound trigger: its before-statement section checks the policy and creates one audit event, its after-each-row section counts affected rows, and its after-statement section writes that count to the same audit event. A row trigger alone would create one event per row for a multirow statement, while a simple statement trigger cannot share row counts across timing sections without package-global state. The compound trigger keeps that state private to one statement and avoids querying the mutating table.

## 3. Auditing denied attempts

The audit writer uses `PRAGMA AUTONOMOUS_TRANSACTION` and commits only the audit row. A denied trigger call records DENIED and then raises `-20622`; the failed business statement rolls back, but its audit record is in a separate transaction and remains. If the audit write itself fails, the policy stops the business DML. ALLOWED means the date rule authorized the attempt; a later unrelated constraint error does not change that policy decision. The compound trigger adds `rows_affected` after a successful statement.

## 4. Performance and SQL Trace

Two trace scripts cover batch creation and the multi-step cut workflow. Each enables waits and bind capture in its own SQL*Plus session, rolls its business changes back, and prints the server trace-file path. Both raw server trace files and TKPROF output are saved in `trace/`.

| Transaction | Parse count / elapsed | Execute count / elapsed | Fetch count / elapsed | CPU / elapsed | Disk reads | Consistent gets | Current gets |
|---|---:|---:|---:|---:|---:|---:|---:|
| Batch creation | 23 / 0.00 s | 27 / 0.02 s | 15 / 0.00 s | 0.03 / 0.03 s | 0 | 28 | 82 |
| Cut workflow | 58 / 0.01 s | 96 / 0.05 s | 50 / 0.00 s | 0.06 / 0.06 s | 0 | 94 | 386 |

These values sum each statement-level TKPROF Parse/Execute/Fetch row, including SQL run by triggers and PL/SQL. Times are rounded to hundredths of a second, so a displayed 0.00 is below the tool's reporting precision; no physical reads occurred in these cached fixture runs. The cut workflow made more calls and buffer gets than batch creation, as expected for its stock, cut, offcut, alert, trigger, and audit work. This small fixture run is not a production benchmark, and it does not justify a tuning change.

## 5. Access control

`CUTWISE_EMPLOYEE_ROLE` reads business data and can write workshop tables, where triggers enforce the date rule. It cannot modify `HOLIDAYS` or read/write the audit log. `CUTWISE_READONLY_ROLE` has SELECT only. `CUTWISE_HOLIDAY_ADMIN_ROLE` can maintain holidays and read audit evidence. `CUTWISE_AUDITOR_ROLE` reads audit rows and reporting views. Roles are created without assigning them to invented permanent users; a DBA grants them to existing named accounts. The privilege test uses a temporary read-only account and removes it after verification. The schema owner remains trusted because an object owner can alter or disable its own triggers.

## 6. SQL injection

Injection could occur if untrusted values were concatenated into dynamic SQL. These Phase VI objects use static SQL; predicates compare user values as bind variables and no `EXECUTE IMMEDIATE` is used. `tests/02_sql_injection_test.sql` supplies SQL-looking text as a product-code value and checks that it is treated literally, not executed. The object-source review query checks for dynamic SQL. Least-privilege roles limit damage if an application is compromised.

## 7. Testing date-dependent behavior

The test package provides a session-only date override. As schema owner, tests simulate Monday (denied), a non-holiday Saturday (allowed), and a stored weekend holiday (denied) while the database clock remains unchanged. Weekday INSERT, UPDATE, and DELETE checks confirm the same policy trigger path. The test verifies the database user and audit rows after rolling back business fixtures. The override is not granted to employee or read-only roles and is cleared after each run.

**Execution evidence:** tests ran on 2026-12-13 in Oracle AI Database 26ai Free, PDB `B_28870_DORCAS_CUTWISE_DB`. The compile check found no compiler errors and all 19 Phase VI entries were VALID. Function checks passed for weekday restriction, non-holiday weekend allowance, and configured-holiday restriction. DML checks passed for weekday INSERT/UPDATE/DELETE denial, weekend INSERT allowance, holiday INSERT denial, audit persistence after rollback, and the compound-trigger affected-row count. The injection payload was treated as a literal. A temporary user granted only `CUTWISE_READONLY_ROLE` received ORA-41900 on UPDATE; the temporary account was then removed. SQL*Plus output is in `tests/results/`, and eight genuine image captures of the results are in `screenshots/`.

## 8. Feedback

My design feedback is that putting the date decision in one function keeps the simple and compound triggers consistent, and the autonomous audit writer gives denied attempts a durable record without committing the user's business changes. The hardest design part was testing date-dependent behavior and preserving audit evidence when the main DML is rejected. The completed trace shows substantially more SQL calls and buffer gets in the cut workflow; I would run a realistic-volume workload before choosing any performance changes. I would also automate importing verified public holidays.

## Evidence checklist

- [x] Compile status and PDB identity
- [x] Weekday INSERT, UPDATE, DELETE denied with the clear error
- [x] Weekend INSERT allowed
- [x] Holiday INSERT denied
- [x] ALLOWED and DENIED audit rows remain after test rollback
- [x] Compound trigger affected-row count
- [x] SQL injection test output
- [x] Read-only account receives a privilege error
- [x] Batch creation and cut-workflow TKPROF files and measured comparison

## Screenshot evidence

The screenshots are real PNG captures of the displayed Oracle results. The screenshot index embeds all eight images: [`../screenshots/README.md`](../screenshots/README.md).
