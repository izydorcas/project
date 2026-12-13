# Phase V — PL/SQL Development

**Student:** Dorcas Izabayo · **ID:** 28870 · **Group:** B (Tuesday)  
**Project:** CutWise Project · **PDB:** `b_28870_dorcas_cutwise_db`

This folder implements database business logic for the Phase IV schema. The UCI benchmark does not contain workshop material usage or waste data, so the workflows below operate on real workshop rows when they are entered; they do not seed fabricated production records.

## Start here

| Need | File or folder |
|---|---|
| Design answers, conventions, transaction policy, and run order | This README |
| Calculations and lookups | [`plsql/functions/`](plsql/functions/) |
| Related cutting workflow and its private helpers | [`plsql/packages/`](plsql/packages/) |
| Batch, assembly, and bulk status procedures | [`plsql/procedures/`](plsql/procedures/) |
| Business questions answered with analytic windows | [`plsql/analytics/`](plsql/analytics/) |
| Test scripts, expected checks, and actual result recording | [`tests/`](tests/) |
| PDB-labeled evidence capture instructions | [`screenshots/README.md`](screenshots/README.md) |

## Design answers

### 1. Business problems and why the logic belongs in the database

- `fn_cut_scrap_pct` calculates scrap percentage using the same issued-quantity denominator used by cutting records and wastage alerts.
- `fn_roll_inventory_value` looks up the remaining value of one roll using its available quantity and unit cost.
- `fn_batch_remaining_units` reports planned units still outstanding for one batch.
- `pkg_cutwise_workflow.pr_record_cut` records one cut as a single unit: it locks the batch and roll, checks that the batch, roll, and pattern agree, consumes stock, records a positive offcut, and creates an alert when the product scrap limit is exceeded.
- `pr_create_batch` creates a batch with its optional default pattern; the Phase IV trigger checks that pattern belongs to the selected product.
- `pr_log_assembly_event` records a stage event and updates batch status and completed units for packed output.
- `pr_sync_roll_statuses` repairs OPEN/EMPTY labels in bounded bulk batches while preserving HOLD rolls; its IN OUT count lets a caller accumulate work across calls.

These rules protect shared inventory and traceability no matter which client submits a transaction. The database can lock stock rows and enforce the Phase IV keys and checks at the point of change.

The explicit cursor in `pr_sync_roll_statuses` selects non-HOLD rolls whose OPEN/EMPTY label disagrees with available stock. `BULK COLLECT ... LIMIT 200` and `FORALL` reduce SQL-to-PL/SQL context switches when many rows need repair; a small result set uses the same bounded process.

### 2. Surviving column type or size changes

Procedure and function parameters, local variables, and fetched values use table-column `%TYPE` anchors where they represent a column. This keeps PL/SQL declarations aligned with the Phase IV schema if a column's precision or size changes. Calculated percentages use `NUMBER`; output formatting and display size belong to the caller.

### 3. Values that may change

The scrap limit is read from `PRODUCT.scrap_limit_pct`, material cost and stock are read from `MATERIAL_ROLL`, and valid statuses are enforced by Phase IV constraints. No threshold is copied into PL/SQL. `pr_create_batch` and the workflow procedures accept IN values and return generated keys/counts with OUT parameters; `pr_sync_roll_statuses` uses IN OUT so callers can accumulate the number updated. Sequence values generate keys; alert references are derived from the generated cut ID. The bulk cursor limit is a performance setting, not a business rule.

### 4. Errors and user messages

Business-rule failures use documented `-200xx` application errors. Duplicate references, missing rows, invalid foreign keys, and unexpected Oracle failures are mapped to readable messages in every public subprogram. A caller can inspect `SQLCODE` and `SQLERRM`. The original transaction remains under caller control; failed workflows roll back only their own work to a savepoint.

### 5. Transaction ownership

No business procedure commits. The application or SQL*Plus caller decides whether to `COMMIT` the complete user operation or `ROLLBACK` it. `pkg_cutwise_workflow.pr_record_cut` and the write procedures establish a savepoint and roll back their own partial changes on failure. The transaction test deliberately rolls back a successful cut and verifies the roll quantity and inserted rows are restored. This avoids a hidden commit that could make a larger caller transaction impossible to undo.

### 6. Window results and decisions

The analytics scripts rank teams within departments, compare a team's daily productivity with its previous observation, calculate cumulative overtime by department, and show a seven-observation moving productivity average per team. These can help prioritize coaching, spot trend changes, plan labor, and distinguish a sustained change from a single-day fluctuation. They are read-only queries; none treats the benchmark as CutWise cutting-yield data.

### 7. Proving objects compile

Run `tests/00_compile_check.sql` after all numbered objects. It reports invalid Phase V objects and their compiler messages from `USER_ERRORS`, then reports the status of every created function, procedure, and package. A successful check has no error rows and all objects VALID. Capture the output in the PDB-labeled test evidence.

### 8. Naming convention

Standalone procedures use `pr_`, functions `fn_`, packages `pkg_`, package-private helpers `f_` or `p_`, cursors `c_`, exceptions `e_`, IN parameters `p_`, OUT parameters `p_..._out`, and local variables `l_`. Names describe the business action or value. Consistent prefixes make APIs, local state, and private implementation easy to distinguish during review.

## Run order

Connect as `DORCAS_ADMIN` to `B_28870_DORCAS_CUTWISE_DB` after completing Phase IV. Run each script once, in this order:

1. `plsql/functions/01_fn_cut_scrap_pct.sql`
2. `plsql/functions/02_fn_roll_inventory_value.sql`
3. `plsql/functions/03_fn_batch_remaining_units.sql`
4. `plsql/packages/01_pkg_cutwise_workflow_spec.sql`
5. `plsql/packages/02_pkg_cutwise_workflow_body.sql`
6. `plsql/procedures/01_pr_create_batch.sql`
7. `plsql/procedures/02_pr_log_assembly_event.sql`
8. `plsql/procedures/03_pr_sync_roll_statuses.sql`
9. `plsql/analytics/01_team_productivity_rank.sql` through `04_team_productivity_moving_average.sql` (read-only)
10. Run `tests/00_compile_check.sql`, then `tests/01_phase5_workflow_tests.sql`.

The scripts contain identity headers and use SQL*Plus commands. Run them in the order shown; the package body depends on `fn_cut_scrap_pct`. The standalone procedures are independent of the package. The Phase IV schema must already exist, with its sequences, tables, trigger, and constraints installed.

## Test evidence status

The test script covers normal calls, boundary values, invalid IDs and quantities, all public subprograms, and rollback after a successful cut. `tests/results/` is for the actual SQL*Plus spool output. `screenshots/README.md` explains how to capture outputs with the project PDB visible. No result file should be described as a successful database execution until it has been captured from Oracle.
