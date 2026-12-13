# Phase V test plan and result recording

Run the scripts as `DORCAS_ADMIN` in the project PDB after installing the Phase V objects. `00_compile_check.sql` proves compilation status. `01_phase5_workflow_tests.sql` prints expected checks against actual values and spools the real run to `tests/results/phase5_test_results.txt`.

The workflow test creates temporary fixture rows in the current transaction and ends with an outer rollback. Run it in a dedicated session with no concurrent Phase V writers: the late-failure atomicity check predicts the next cutting sequence value so it can force an offcut uniqueness error after the cutting row and stock update have occurred. Sequence increments themselves are not transactional; all fixture table rows and stock changes are rolled back.

| Object | Normal | Boundary / invalid case |
|---|---|---|
| `fn_cut_scrap_pct` | 10 of 100 returns 10.00 | zero issued and scrap greater than issued are rejected |
| `fn_roll_inventory_value` | available quantity × unit cost | missing roll is reported |
| `fn_batch_remaining_units` | planned less completed | missing batch is reported |
| `pr_create_batch` | creates a planned batch and returns its ID | zero planned units is rejected |
| `pkg_cutwise_workflow.pr_record_cut` | consumes stock, writes a cut/offcut, raises an alert above threshold | over-issue rejected; forced late offcut error restores stock and removes partial cut |
| `pr_log_assembly_event` | records PACKED output and updates completed units | units out above units in rejected |
| `pr_sync_roll_statuses` | updates a stale OPEN/EMPTY label using explicit cursor and bulk DML | negative IN OUT count rejected; HOLD label remains unchanged |

The result directory is empty until the SQL*Plus test script is run against Oracle. This avoids presenting expected output as an observed database result.
