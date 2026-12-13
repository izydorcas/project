# Phase IV — Tables, Data Loading and Validation

**Student:** Dorcas Izabayo · **ID:** 28870 · **Group:** B (Tuesday)  
**Project:** CutWise Project · **PDB:** `b_28870_dorcas_cutwise_db`

## Deliverables

- [Phase IV report (PDF)](Phase_IV_CutWise_Report.pdf) · [printable HTML source](Phase_IV_CutWise_Report.html)
- [Final ERD (PNG)](docs/design/erd.png) · [editable Graphviz source](docs/design/erd.dot)
- [Complete data dictionary and delete-rule decisions](docs/design/data_dictionary.md)
- [DDL scripts](database/ddl/) · [staging and load scripts](database/dml/) · [tests](database/tests/) · [queries](queries/)
- [Execution screenshots and SQL*Plus evidence](screenshots/)
- [Original source dataset](../phase2/data/raw/garments_worker_productivity.csv) · [dataset card](../phase2/data/dataset_card.md)

## Find each requirement

| Assignment item | Phase IV files |
|---|---|
| ERD, keys, relationships and delete rules | `docs/design/erd.png`, `docs/design/erd.dot`, `docs/design/data_dictionary.md` |
| Table purposes, normalization, every column and FK decisions | `docs/design/data_dictionary.md` |
| Tables and named constraints | `database/ddl/01_create_tables.sql`, `database/ddl/02_constraints.sql` |
| Indexes and justifications | `database/ddl/03_indexes.sql`, `docs/design/data_dictionary.md`, `queries/12_index_plan_before.sql`, `queries/13_index_plan_after.sql` |
| Views and their results | `database/ddl/04_views.sql`, `queries/15_view_demonstration.sql`, `screenshots/view_results.txt` |
| Staging, cleaning, and normalized load | `database/dml/05_staging_load.sql`, `database/dml/06_clean.sql`, `database/dml/07_load_tables.sql`, `queries/16_cleaning_summary.sql` |
| Constraint and delete-rule demonstrations | `database/tests/08_constraint_tests.sql`, `database/tests/09_cascade_tests.sql` |
| Counts, orphan checks, and constraint status | `database/tests/10_validation.sql`, `queries/14_phase4_evidence.sql` |
| Captured execution proof with PDB identity | `screenshots/README.md` and the linked `.png`, `.txt`, and `.log` evidence files |

## Data at a glance

- The source CSV has 1,197 records. It is preserved unchanged at `../phase2/data/raw/garments_worker_productivity.csv`.
- All 1,197 rows are staged as text and represented in the normalized benchmark tables; the validation evidence reports zero loader rejects and zero orphan observations.
- The four benchmark tables are `DEPARTMENT`, `PRODUCTION_TEAM`, `PRODUCTION_DAY`, and `PRODUCTIVITY_OBSERVATION`.
- The nine CutWise workshop tables are intentionally empty: the source benchmark contains no roll, cutting, offcut, batch-cost, or workshop measurements. No sample values are presented as real data.
- For the result behind each figure, use the matching text output in `screenshots/`; the SQL*Loader details are in `screenshots/staging_load.log`.

## What was implemented

The local Oracle AI Database Free 26ai PDB contains 14 Phase IV tables: an all-text staging table, four normalized tables for the real UCI garment-productivity benchmark, and nine CutWise operational tables for material rolls, patterns, batches, cutting, offcuts, assembly, and alerts. Named sequences provide numeric surrogate keys. Every project NOT NULL, primary key, foreign key, unique, and check constraint is named, enabled, and validated. Indexes are stored in `CUTWISE_IDX`; data tables are in `CUTWISE_DATA`.

SQL*Loader staged all 1,197 CSV records. Cleaning trims spaces, maps `sweing` to `sewing`, converts dates/numbers, preserves blank WIP as NULL, retains measured productivity values above 1, and checks duplicate date/team keys. The normalized observation table also contains 1,197 rows. No orphan observations were found.

The benchmark does not measure fabric/leather consumption, scrap, offcuts, or cost. Its facts are therefore not inserted into CutWise operational tables. The operational tables and views are built and constrained but have zero records until authorized workshop data is gathered; the report does not invent those business facts.

## Run order

Use SQL Developer or SQL*Plus connected to `DORCAS_ADMIN` in the project PDB. Run once, in order:

1. `database/ddl/01_create_tables.sql`
2. `database/ddl/02_constraints.sql`
3. `database/dml/05_staging_load.sql`, then load the CSV with SQL*Loader and `database/dml/garment_productivity.ctl`
4. `database/dml/06_clean.sql`
5. `database/dml/07_load_tables.sql`
6. `database/ddl/03_indexes.sql`
7. `database/ddl/04_views.sql`
8. `database/tests/08_constraint_tests.sql`, `09_cascade_tests.sql`, and `10_validation.sql`
9. `queries/11_reporting_queries.sql`, `queries/14_phase4_evidence.sql`, `queries/15_view_demonstration.sql`, and `queries/16_cleaning_summary.sql`

Before `03_indexes.sql`, run `queries/12_index_plan_before.sql`; run `queries/13_index_plan_after.sql` after it. The before/after outputs are in `screenshots/index_plan_before.txt` and `screenshots/index_plan_after.txt`.

`garment_productivity.ctl` expects the source CSV at `/tmp/cutwise/phase4/garments_worker_productivity.csv` and skips its header row. Copy the untouched source from `phase2/data/raw/garments_worker_productivity.csv` to that location in the database host/container, then run SQL*Loader from a shell and enter the PDB password only at the prompt. Do not put passwords in scripts or repository files.

`07_load_tables.sql` can be rerun: it deletes and rebuilds only the four benchmark dimension/fact tables from staging, in parent-first order. It does not alter CutWise operational records. The DDL scripts are create-once; do not run them again on an existing schema.

## Constraint and delete-rule evidence

`08_constraint_tests.sql` produces rejected DML examples for NOT NULL, CHECK, UNIQUE, FOREIGN KEY, and PRIMARY KEY constraints, with Oracle error numbers/messages. `09_cascade_tests.sql` demonstrates `ON DELETE SET NULL`, a parent delete rejected by NO ACTION, and `ON DELETE CASCADE`, then rolls its test rows back. `10_validation.sql` compares row counts, checks for orphans, lists constraint state, queries the views, and confirms the unpopulated operational tables. The Oracle read-only-view metadata row is an Oracle-generated object constraint; table constraints are listed separately and all are `ENABLED` / `VALIDATED`.

## Numbered scripts

| Script | Purpose |
|---|---|
| `01_create_tables.sql` | Staging, normalized benchmark, and CutWise operational tables in `CUTWISE_DATA`. |
| `02_constraints.sql` | Named NOT NULL, PK, FK, UQ, CK constraints and the default-pattern/product consistency trigger. |
| `03_indexes.sql` | Foreign-key, composite, and function-based indexes in `CUTWISE_IDX`. |
| `04_views.sql` | Joined detail view, grouped summary view, read-only open-batch view, and batch-yield view. |
| `05_staging_load.sql` | Clears and describes the all-text staging table before CSV import. |
| `06_clean.sql` | Records source quality counts and documented normalization decisions. |
| `07_load_tables.sql` | Loads normalized source facts and dimensions. |
| `08_constraint_tests.sql` | Shows constraint rejections and the data dictionary status. |
| `09_cascade_tests.sql` | Proves delete actions using reversible test records. |
| `10_validation.sql` | Checks counts, references, constraints, and views. |

