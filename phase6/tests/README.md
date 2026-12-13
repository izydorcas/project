# Phase VI test plan

Run as `DORCAS_ADMIN` in the project PDB after installing Phase IV and Phase VI objects. Use a dedicated session for tests that modify or roll back fixture data.

| Script | Coverage |
|---|---|
| `00_phase6_function_tests.sql` | Date override: weekday denied, non-holiday weekend allowed, stored holiday denied; test holiday row rolls back. |
| `01_phase6_dml_audit_tests.sql` | Weekday INSERT/UPDATE/DELETE denied; weekend INSERT allowed; holiday INSERT denied; audit persists after fixture rollback with user and policy outcome. |
| `02_sql_injection_test.sql` | SQL-looking input remains a literal value in a static predicate. |
| `03_readonly_privilege_test.sql` | Run as a user granted `CUTWISE_READONLY_ROLE`; UPDATE should return a privilege error (Oracle 26ai returns ORA-41900). |
| `04_compile_check.sql` | Reports compiler errors and verifies all 19 Phase VI function/package/trigger entries are VALID. |

The session date override is package state, not a table setting. It is used to test dates without changing the database host clock, and the employee/read-only roles receive no EXECUTE grant on its package. Tests clear the override and roll fixture data back. Autonomous audit rows intentionally remain.

Observed SQL*Plus output is saved in [`results/`](results/). On 2026-12-13, the function tests passed for weekday, weekend, and holiday dates; the DML tests passed for weekday INSERT/UPDATE/DELETE denials, weekend allowance, holiday denial, autonomous audit persistence, and the compound-trigger row count. The injection check passed. All 19 Phase VI entries compiled VALID. A temporary account with only `CUTWISE_READONLY_ROLE` received the expected ORA-41900 on UPDATE; that account was dropped after capture. Matching PNG captures are in [`../screenshots/`](../screenshots/).
