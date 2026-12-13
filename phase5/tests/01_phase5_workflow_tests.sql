-- Name: Dorcas Izabayo | Student ID: 28870 | Group: B (Tuesday)
-- Project: CutWise Project | Phase V
SET SERVEROUTPUT ON
SET FEEDBACK ON
SET PAGESIZE 100
SET LINESIZE 160
WHENEVER SQLERROR EXIT SQL.SQLCODE
SPOOL tests/results/phase5_test_results.txt

PROMPT Phase V tests: record this output with the project PDB visible.
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') pdb_name,
       SYS_CONTEXT('USERENV', 'SESSION_USER') session_user
  FROM dual;

DECLARE
  l_test_stamp VARCHAR2(20) := TO_CHAR(SYSTIMESTAMP, 'YYMMDDHH24MISSFF3');
  l_material_type_id material_type.material_type_id%TYPE;
  l_product_id product.product_id%TYPE;
  l_pattern_id pattern.pattern_id%TYPE;
  l_roll_id material_roll.roll_id%TYPE;
  l_hold_roll_id material_roll.roll_id%TYPE;
  l_stale_roll_id material_roll.roll_id%TYPE;
  l_batch_id production_batch.batch_id%TYPE;
  l_cut_id cutting_run.cutting_run_id%TYPE;
  l_predicted_cut_id cutting_run.cutting_run_id%TYPE;
  l_event_id assembly_event.assembly_event_id%TYPE;
  l_count PLS_INTEGER;
  l_rows_updated PLS_INTEGER := 0;
  l_value NUMBER;
  l_status material_roll.roll_status%TYPE;
  l_remaining production_batch.planned_units%TYPE;
  l_before_qty material_roll.available_qty%TYPE;
  l_error_code PLS_INTEGER;

  PROCEDURE assert_true(p_condition BOOLEAN, p_label VARCHAR2) IS
  BEGIN
    IF p_condition IS NULL OR NOT p_condition THEN
      RAISE_APPLICATION_ERROR(-20310, 'FAIL: ' || p_label);
    END IF;
    DBMS_OUTPUT.PUT_LINE('PASS: ' || p_label);
  END;
BEGIN
  SAVEPOINT sp_phase5_fixture;

  -- Isolated, temporary fixture rows. The outer rollback removes every row below.
  l_material_type_id := seq_material_type.NEXTVAL;
  INSERT INTO material_type (
    material_type_id, material_type_code, material_name, material_kind, base_unit
  ) VALUES (
    l_material_type_id, 'T' || l_test_stamp, 'Phase V Test ' || l_test_stamp,
    'FABRIC', 'M'
  );

  l_product_id := seq_product.NEXTVAL;
  INSERT INTO product (
    product_id, product_code, product_name, product_kind, scrap_limit_pct
  ) VALUES (
    l_product_id, 'T' || l_test_stamp, 'Phase V Test ' || l_test_stamp,
    'APPAREL', 5
  );

  l_pattern_id := seq_pattern.NEXTVAL;
  INSERT INTO pattern (
    pattern_id, pattern_code, version_no, product_id, effective_from, effective_to
  ) VALUES (
    l_pattern_id, 'T' || l_test_stamp, 1, l_product_id, TRUNC(SYSDATE), NULL
  );

  l_roll_id := seq_material_roll.NEXTVAL;
  INSERT INTO material_roll (
    roll_id, roll_code, material_type_id, received_on, received_qty,
    available_qty, unit_cost, roll_status
  ) VALUES (
    l_roll_id, 'T' || l_test_stamp, l_material_type_id, TRUNC(SYSDATE),
    100, 100, 2.50, 'OPEN'
  );

  pr_create_batch(
    'TB' || l_test_stamp, l_product_id, l_pattern_id, 100, TRUNC(SYSDATE), l_batch_id
  );
  SELECT COUNT(*) INTO l_count FROM production_batch WHERE batch_id = l_batch_id;
  assert_true(l_count = 1, 'pr_create_batch creates one batch and returns its key');

  l_error_code := 0;
  BEGIN
    pr_create_batch(
      'TZ' || l_test_stamp, l_product_id, l_pattern_id, 0, TRUNC(SYSDATE), l_cut_id
    );
  EXCEPTION
    WHEN OTHERS THEN l_error_code := SQLCODE;
  END;
  assert_true(l_error_code = -20202, 'pr_create_batch rejects zero planned units with -20202');

  l_value := fn_cut_scrap_pct(10, 1);
  assert_true(l_value = 10, 'fn_cut_scrap_pct returns 10.00 for one of ten');
  assert_true(fn_cut_scrap_pct(10, 0) = 0, 'fn_cut_scrap_pct accepts the zero-scrap boundary');
  l_error_code := 0;
  BEGIN
    l_value := fn_cut_scrap_pct(10, 11);
  EXCEPTION
    WHEN OTHERS THEN l_error_code := SQLCODE;
  END;
  assert_true(l_error_code = -20052, 'fn_cut_scrap_pct rejects scrap greater than material issued');

  l_error_code := 0;
  BEGIN
    l_value := fn_cut_scrap_pct(0, 0);
  EXCEPTION
    WHEN OTHERS THEN l_error_code := SQLCODE;
  END;
  assert_true(l_error_code = -20051, 'fn_cut_scrap_pct rejects zero issued material');

  l_value := fn_roll_inventory_value(l_roll_id);
  assert_true(l_value = 250, 'fn_roll_inventory_value returns available quantity times unit cost');
  l_error_code := 0;
  BEGIN
    l_value := fn_roll_inventory_value(-999999);
  EXCEPTION
    WHEN OTHERS THEN l_error_code := SQLCODE;
  END;
  assert_true(l_error_code = -20061, 'fn_roll_inventory_value reports a missing roll');

  pkg_cutwise_workflow.pr_record_cut(
    'CUT-' || l_test_stamp, l_batch_id, l_roll_id, l_pattern_id,
    20, 12, 3, 5, 10, l_cut_id
  );
  SELECT available_qty INTO l_before_qty FROM material_roll WHERE roll_id = l_roll_id;
  assert_true(l_before_qty = 80, 'pr_record_cut consumes issued stock');
  SELECT COUNT(*) INTO l_count FROM offcut WHERE cutting_run_id = l_cut_id;
  assert_true(l_count = 1, 'pr_record_cut records a positive recovered offcut');
  SELECT COUNT(*) INTO l_count FROM wastage_alert WHERE cutting_run_id = l_cut_id;
  assert_true(l_count = 1, 'pr_record_cut creates an alert above the product scrap limit');

  l_error_code := 0;
  BEGIN
    pkg_cutwise_workflow.pr_record_cut(
      'OVER-' || l_test_stamp, l_batch_id, l_roll_id, l_pattern_id,
      1000, 500, 200, 300, 1, l_predicted_cut_id
    );
  EXCEPTION
    WHEN OTHERS THEN l_error_code := SQLCODE;
  END;
  assert_true(l_error_code = -20125, 'pr_record_cut rejects issuing more than roll stock');

  -- Force a late unique-key failure after the cut insert and stock update.
  -- The next sequence value is predictable here because this test requires an isolated session.
  l_predicted_cut_id := seq_cutting_run.NEXTVAL + 1;
  INSERT INTO offcut (
    offcut_id, offcut_code, cutting_run_id, recovered_qty, reserved_qty,
    recovered_at, offcut_status
  ) VALUES (
    seq_offcut.NEXTVAL, 'OC-' || TO_CHAR(l_predicted_cut_id), l_cut_id,
    1, 0, SYSTIMESTAMP, 'AVAILABLE'
  );
  l_before_qty := 80;
  l_error_code := 0;
  BEGIN
    pkg_cutwise_workflow.pr_record_cut(
      'LATE-' || l_test_stamp, l_batch_id, l_roll_id, l_pattern_id,
      10, 7, 2, 1, 1, l_predicted_cut_id
    );
  EXCEPTION
    WHEN OTHERS THEN l_error_code := SQLCODE;
  END;
  assert_true(l_error_code = -20131, 'late offcut failure returns a readable duplicate-reference error');
  SELECT available_qty INTO l_value FROM material_roll WHERE roll_id = l_roll_id;
  SELECT COUNT(*) INTO l_count FROM cutting_run WHERE cutting_run_ref = 'LATE-' || l_test_stamp;
  assert_true(l_value = l_before_qty AND l_count = 0,
    'failed cut leaves roll quantity unchanged and removes the partially inserted cut');

  l_remaining := fn_batch_remaining_units(l_batch_id);
  assert_true(l_remaining = 100, 'fn_batch_remaining_units reports planned minus completed units');
  l_error_code := 0;
  BEGIN
    l_remaining := fn_batch_remaining_units(-999999);
  EXCEPTION
    WHEN OTHERS THEN l_error_code := SQLCODE;
  END;
  assert_true(l_error_code = -20071, 'fn_batch_remaining_units reports a missing batch');

  pr_log_assembly_event(
    'EV-' || l_test_stamp, l_batch_id, 'PACKED', 100, 80,
    'Phase V automated test', l_event_id
  );
  SELECT completed_units INTO l_remaining FROM production_batch WHERE batch_id = l_batch_id;
  assert_true(l_remaining = 80, 'pr_log_assembly_event records packed units on the batch');

  l_error_code := 0;
  BEGIN
    pr_log_assembly_event(
      'BAD-' || l_test_stamp, l_batch_id, 'SEWING', 5, 6,
      NULL, l_event_id
    );
  EXCEPTION
    WHEN OTHERS THEN l_error_code := SQLCODE;
  END;
  assert_true(l_error_code = -20224, 'pr_log_assembly_event rejects units out above units in');

  l_stale_roll_id := seq_material_roll.NEXTVAL;
  INSERT INTO material_roll (
    roll_id, roll_code, material_type_id, received_on, received_qty,
    available_qty, unit_cost, roll_status
  ) VALUES (
    l_stale_roll_id, 'S' || l_test_stamp, l_material_type_id, TRUNC(SYSDATE),
    5, 0, 1, 'OPEN'
  );
  l_hold_roll_id := seq_material_roll.NEXTVAL;
  INSERT INTO material_roll (
    roll_id, roll_code, material_type_id, received_on, received_qty,
    available_qty, unit_cost, roll_status
  ) VALUES (
    l_hold_roll_id, 'H' || l_test_stamp, l_material_type_id, TRUNC(SYSDATE),
    5, 5, 1, 'HOLD'
  );

  l_rows_updated := -1;
  l_error_code := 0;
  BEGIN
    pr_sync_roll_statuses(l_rows_updated);
  EXCEPTION
    WHEN OTHERS THEN l_error_code := SQLCODE;
  END;
  assert_true(l_error_code = -20241, 'pr_sync_roll_statuses rejects a negative IN OUT count');
  l_rows_updated := 0;
  pr_sync_roll_statuses(l_rows_updated);
  SELECT roll_status INTO l_status FROM material_roll WHERE roll_id = l_stale_roll_id;
  assert_true(l_status = 'EMPTY' AND l_rows_updated >= 1,
    'pr_sync_roll_statuses bulk-updates the zero-stock roll');
  SELECT roll_status INTO l_status FROM material_roll WHERE roll_id = l_hold_roll_id;
  assert_true(l_status = 'HOLD', 'pr_sync_roll_statuses preserves HOLD status');

  ROLLBACK TO sp_phase5_fixture;
  SELECT COUNT(*) INTO l_count FROM production_batch WHERE batch_id = l_batch_id;
  assert_true(l_count = 0, 'outer rollback removes the complete test fixture');
  DBMS_OUTPUT.PUT_LINE('PASS: all Phase V workflow checks completed.');
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK TO sp_phase5_fixture;
    DBMS_OUTPUT.PUT_LINE('FAIL: ' || SQLCODE || ' ' || SQLERRM);
    RAISE;
END;
/

SPOOL OFF
