# CutWise — Textile Cutting Yield and Offcut Recovery

**Student:** Dorcas Izabayo · **Student ID:** 28870 · **Group:** B (Tuesday)  
**Course:** INSY 8311 — Database Development with PL/SQL  
**Instructor:** Eric Maniraguha  
**Project PDB:** `B_28870_DORCAS_CUTWISE_DB`  
**GitHub repository:** URL not configured in this local checkout; add the repository URL before submission.

CutWise addresses the difficulty small apparel and handcrafted-bag workshops have tracing issued material, planned and completed output, usable offcuts, scrap, and remaining stock. The database provides normalized reference data, transaction-safe PL/SQL workflows, date-policy triggers, and an audit log. A live read-only Streamlit monitor shows Phase VI audit events and Phase IV productivity results.

## Problem and objectives

Paper-based workshop records can separate a material roll from the batch, pattern, cut, offcut, and assembly stage that used it. Without consistent quantities, it is hard to reconcile material cost, scrap, reusable remnants, and work in progress.

**Main objective:** design a database-backed workflow for tracing textile or leather material through batch cutting and offcut recovery.

**Specific objectives:**

- Normalize the public garment-productivity benchmark while preserving its source values and quality findings.
- Keep benchmark facts separate from workshop-only roll, cutting, offcut, and cost data.
- Use PL/SQL procedures, functions, packages, and analytic SQL for repeatable operations and reporting.
- Enforce weekday/holiday DML rules, least-privilege access, and persistent allowed/denied auditing.
- Present live PDB audit and productivity results in an interactive, read-only dashboard.

## Data source

The benchmark is UCI's [*Productivity Prediction of Garment Employees* dataset](https://archive.ics.uci.edu/dataset/597/productivity): 1,197 records, 15 fields, CSV size 92.7 KB, licensed CC BY 4.0. The untouched file is [`data/raw/garments_worker_productivity.csv`](data/raw/garments_worker_productivity.csv); the full counts, scope limits, and quality findings are in the [dataset card](data/dataset_card.md).

The initial scan found 506 blank WIP values, 37 `actual_productivity` values above 1, no duplicate candidate keys, and no invalid dates. Blank WIP remains NULL; the values above 1 are preserved for review. This benchmark has no verified roll, fabric/leather use, cut yield, scrap, offcut, or batch-cost facts, so those operational tables are not seeded from it.

## Phase I — Business Process Modeling

The Phase I exam brief requires a student-created and published swimlane diagram and explanation. Those completed artifacts and their public link were not present in this workspace. The brief also prohibits generative-AI creation or modification of Phase I work, so no diagram or explanation has been fabricated here.

- **Modeling tool:** add the tool you used (draw.io, Lucidchart, or Canva).
- **Published diagram link:** **add your student-published view link here before submission.**
- **Supporting explanation:** add your own `docs/business_process/business_process_explanation.pdf`.
- Status details: [`docs/business_process/README.md`](docs/business_process/README.md).

## Database design

The [ERD image](docs/design/erd.png) and [editable diagrams.net source](docs/design/erd.drawio) accompany the [normalization analysis](docs/design/normalization.md) and [data dictionary](docs/design/data_dictionary.md). The model has four normalized tables for the source-backed benchmark and nine separate CutWise workshop tables. Physical columns, constraints, and Oracle delete behavior are also in [`phase4/docs/design/data_dictionary.md`](phase4/docs/design/data_dictionary.md).

## Business logic, triggers, and security

- **Phase V:** `pr_create_batch`, `pr_log_assembly_event`, `pr_sync_roll_statuses`, the `pkg_cutwise_workflow` cut workflow, scrap/inventory/remaining-unit functions, and window-function analytics.
- **Phase VI:** weekday/public-holiday DML guards on the 13 business tables, the `MATERIAL_ROLL` compound audit trigger, a holiday-calendar audit trigger, an autonomous audit writer, and employee/read-only/holiday-admin/auditor roles.
- **Security evidence:** weekday and holiday writes were denied, non-holiday weekend writes were allowed, audit rows persisted after rollback, a read-only account received ORA-41900 on UPDATE, and SQL-looking input was treated as a literal. All 19 Phase VI function/package/trigger entries compiled VALID.
- Read the detailed [Phase V](phase5/README.md) and [Phase VI](phase6/README.md) guides and view the [audit query](phase6/queries/01_audit_log_review.sql).

## Innovation

The innovation is **CutWise Live Monitor**, a Streamlit 1.68.0 read-only security and productivity dashboard connected to this PDB through python-oracledb 26.2.0 Thin mode. It groups live DENIED/ALLOWED audit events by day and user and reads actual productivity summaries from Phase IV views. Its dedicated `CUTWISE_DASHBOARD` account receives `CREATE SESSION` and `CUTWISE_AUDITOR_ROLE` only; the dashboard has no DML interface and uses bound filters. See [`innovation/README.md`](innovation/README.md) for setup, credentials, security, and run steps. The actual app screenshots are in [`innovation/screenshots/`](innovation/screenshots/).

The local app is currently available at `http://localhost:8501` while its Streamlit process and Oracle PDB are running. The user dashboard credential is stored only in the ignored local `innovation/.streamlit/secrets.toml`; it is not included in version control.

## Data pipeline

![CutWise data pipeline](docs/pipeline/data_pipeline.png)

The editable diagrams.net source and renderer are in [`docs/pipeline/`](docs/pipeline/). The pipeline separates the actual UCI source and its quality checks from the empty-until-verified workshop tables. The app then reads the PDB audit log and benchmark views; it does not claim workshop yield from unrelated productivity data.

## Challenges and future work

The source contained a `sweing` spelling variant, 506 unknown WIP values, and 37 productivity values above the source's stated 0–1 range. Cleaning normalized the department spelling, kept WIP unknown, and retained the measured values for investigation. The bigger modeling challenge was that the dataset measures garment productivity but not workshop material use, cutting yield, scrap, reusable offcuts, or cost. The operational tables therefore remain empty until authorized workshop measurements are collected. Date-dependent trigger tests use a session override rather than changing the database clock; an autonomous audit transaction preserves denied attempts after business rollback.

Future work is to collect workshop data with permission, import only verified official holiday dates, test concurrent operators and realistic transaction volumes, and then tune the measured hot paths. Any operator write screen should call the existing PL/SQL API through a role that still leaves triggers and constraints in force.

## Run the project in order

These scripts were already run against the local Oracle AI Database Free 26ai container. On a fresh local lab, use the order below. PDB creation, table DDL, and Phase VI roles are create-once operations; do not rerun them on an existing schema. Never place passwords in the repository.

### 1. Create and verify the PDB (fresh Oracle Free container only)

Connect to the container as `SYS AS SYSDBA` and run scripts in [`phase3/database/setup/`](phase3/database/setup/):

1. `01_create_pdb.sql`
2. `02_create_user.sql`
3. `03_tablespaces.sql`
4. `04_archive_log.sql`
5. `05_verify.sql`

`01`–`03` are one-time setup. The Phase III guide documents the actual local container and PDB service: [`phase3/database/setup/README.md`](phase3/database/setup/README.md).

### 2. Create the Phase IV schema and load the source data

Connect as `DORCAS_ADMIN` to `B_28870_DORCAS_CUTWISE_DB`; run in order:

1. [`phase4/database/ddl/01_create_tables.sql`](phase4/database/ddl/01_create_tables.sql)
2. [`phase4/database/ddl/02_constraints.sql`](phase4/database/ddl/02_constraints.sql)
3. [`phase4/database/dml/05_staging_load.sql`](phase4/database/dml/05_staging_load.sql), then use SQL*Loader with [`garment_productivity.ctl`](phase4/database/dml/garment_productivity.ctl). Copy the untouched CSV to the loader host as `/tmp/cutwise/phase4/garments_worker_productivity.csv`.
4. [`phase4/database/dml/06_clean.sql`](phase4/database/dml/06_clean.sql)
5. [`phase4/database/dml/07_load_tables.sql`](phase4/database/dml/07_load_tables.sql)
6. [`phase4/database/ddl/03_indexes.sql`](phase4/database/ddl/03_indexes.sql)
7. [`phase4/database/ddl/04_views.sql`](phase4/database/ddl/04_views.sql)
8. Run [`08_constraint_tests.sql`](phase4/database/tests/08_constraint_tests.sql), [`09_cascade_tests.sql`](phase4/database/tests/09_cascade_tests.sql), and [`10_validation.sql`](phase4/database/tests/10_validation.sql).

For the before/after index-plan demonstration, run queries 12 before step 6 and 13 after it. See [`phase4/README.md`](phase4/README.md) for loader details and all outputs.

### 3. Compile and run Phase V PL/SQL

As `DORCAS_ADMIN`, run the Phase V objects in this order:

1. `phase5/plsql/functions/01_fn_cut_scrap_pct.sql`
2. `phase5/plsql/functions/02_fn_roll_inventory_value.sql`
3. `phase5/plsql/functions/03_fn_batch_remaining_units.sql`
4. `phase5/plsql/packages/01_pkg_cutwise_workflow_spec.sql`
5. `phase5/plsql/packages/02_pkg_cutwise_workflow_body.sql`
6. `phase5/plsql/procedures/01_pr_create_batch.sql`
7. `phase5/plsql/procedures/02_pr_log_assembly_event.sql`
8. `phase5/plsql/procedures/03_pr_sync_roll_statuses.sql`
9. Run analytics `01` through `04` in `phase5/plsql/analytics/`.
10. Run `phase5/tests/00_compile_check.sql` and `phase5/tests/01_phase5_workflow_tests.sql`.

### 4. Install Phase VI policy and run tests

As `DORCAS_ADMIN`, run Phase VI tables, policy package spec/body, policy function, audit package spec/body, simple guards, compound material-roll trigger, and holiday audit trigger from `phase6/plsql/` in the sequence in [`phase6/README.md`](phase6/README.md). Run `phase6/security/01_roles_and_grants.sql` once as a security administrator.

Then run `phase6/tests/04_compile_check.sql`, `00_phase6_function_tests.sql`, `01_phase6_dml_audit_tests.sql`, and `02_sql_injection_test.sql`. Run `03_readonly_privilege_test.sql` in a session for a dedicated test user granted only `CUTWISE_READONLY_ROLE`. The observed output is under `phase6/tests/results/`; trace scripts and TKPROF are under `phase6/trace/`.

### 5. Run the Phase VII innovation

After Phase VI roles exist, create the dashboard user by running [`innovation/sql/01_create_dashboard_user.sql`](innovation/sql/01_create_dashboard_user.sql) once as `DORCAS_ADMIN`. Set up a local virtual environment, install `innovation/requirements.txt`, copy `.streamlit/secrets.toml.example` to the ignored `innovation/.streamlit/secrets.toml`, enter your password, and run:

```bash
streamlit run innovation/app.py
```

The live demonstration script [`innovation/sql/02_live_demo_workflow.sql`](innovation/sql/02_live_demo_workflow.sql) calls `pr_create_batch` and `fn_batch_remaining_units` with a clearly marked P7 fixture, displays the live batch row, and rolls the business fixture back. Autonomous Phase VI audit rows remain. Run it as the owner from the repository root; it sets and clears the Phase VI session date override itself.

## Repository map

- `phase2/`–`phase6/`: original phase deliverables and execution evidence.
- `data/`: raw benchmark and dataset card.
- `docs/design/`, `docs/pipeline/`, `docs/presentation/`: design, pipeline image/source, and final deck.
- `database/`, `plsql/`, `queries/`, `tests/`, `trace/`: consolidated links to phase scripts.
- `innovation/`: connected dashboard source, setup, and live screenshots.
- `screenshots/`: selected execution evidence with the project PDB visible.

## References (APA 7th)

- Productivity Prediction of Garment Employees [Dataset]. (2020). UCI Machine Learning Repository. https://doi.org/10.24432/C51S6D
- Oracle. (n.d.). *python-oracledb: Connecting to Oracle Database*. https://python-oracledb.readthedocs.io/en/stable/user_guide/connection_handling.html
- Streamlit, Inc. (n.d.). *Streamlit documentation*. https://docs.streamlit.io/
