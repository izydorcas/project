# Final demo and defence notes

Use the project PDB and explain the real result at each step. Keep the app read-only; call all workshop procedures from Oracle.

## Six-step live demo

1. Open this repository and its root README. Explain the raw dataset and the separation between the benchmark and workshop tables.
2. Connect to `B_28870_DORCAS_CUTWISE_DB` and run:

   ```sql
   SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name,
          SYS_CONTEXT('USERENV','SESSION_USER') AS database_user
     FROM dual;
   ```

3. In a SQL*Plus/SQL Developer owner session, run [`innovation/sql/02_live_demo_workflow.sql`](../../innovation/sql/02_live_demo_workflow.sql). It sets a session-only Saturday policy date, creates a `P7 DEMO` product and batch, calls `pr_create_batch` and `fn_batch_remaining_units`, displays the row and returned function value, then rolls fixture business rows back. The audit trigger's autonomous ALLOWED events remain. Explain that these are temporary demo fixtures, not workshop facts.
4. Run `phase6/tests/01_phase6_dml_audit_tests.sql`. It simulates a weekday and a holiday, shows denied DML and successful weekend DML, rolls fixture rows back, and checks persistent DENIED audit events. Open `phase6/queries/01_audit_log_review.sql` to show the database user, policy date, table, operation, result, and affected-row count.
5. Explain `phase6/tests/02_sql_injection_test.sql` and show the static SQL/bind design. For access control, the earlier captured `CUTWISE_READONLY_ROLE` result shows ORA-41900 on UPDATE. `CUTWISE_DASHBOARD` is separately SELECT-only.
6. Open `http://localhost:8501`. Show the live PDB/user banner, filter audit results, then switch to the Productivity Benchmark view. The chart is from actual Phase IV view rows; it does not represent cutting yield or scrap.

## Questions to be ready for

- Why does 3NF separate the department, team, day, and observation facts?
- Why is blank WIP NULL, and why were the 37 productivity values above 1 retained?
- Where do material quantity, scrap, and offcut values come from? (Only authorized workshop measurement; not the benchmark.)
- Why does the autonomous audit record remain after rollback?
- Which role can read the audit log? Why can the dashboard not write business rows?
- How does the date override test weekdays without changing the database server clock?
- Which part of `pr_record_cut` locks stock and what transaction owns commit/rollback?

Before the exam, add the student's Phase I published link/artifacts and the actual GitHub repository URL. Review every code path in the slides and rerun the demo from a clean session.
