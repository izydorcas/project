-- Name: Dorcas Izabayo | Student ID: 28870 | Group: B (Tuesday)
-- Project: CutWise Project | Phase V
CREATE OR REPLACE PACKAGE BODY pkg_cutwise_workflow AS

  -- Private: keep generated alert references stable and tied to their source cut.
  FUNCTION f_alert_ref (
    p_cutting_run_id IN cutting_run.cutting_run_id%TYPE
  ) RETURN wastage_alert.alert_ref%TYPE
  IS
  BEGIN
    RETURN 'WA-' || TO_CHAR(p_cutting_run_id);
  EXCEPTION
    WHEN VALUE_ERROR THEN
      RAISE_APPLICATION_ERROR(-20101, 'Could not create a reference for the wastage alert.');
    WHEN OTHERS THEN
      RAISE_APPLICATION_ERROR(-20109, 'Could not create an alert reference: ' || SQLERRM);
  END f_alert_ref;

  -- Private: all three selected records must describe the same active product.
  PROCEDURE p_assert_cut_context (
    p_batch_id   IN production_batch.batch_id%TYPE,
    p_pattern_id IN pattern.pattern_id%TYPE,
    p_product_id OUT production_batch.product_id%TYPE
  )
  IS
    l_batch_status production_batch.batch_status%TYPE;
    l_pattern_product_id pattern.product_id%TYPE;
  BEGIN
    SELECT product_id, batch_status
      INTO p_product_id, l_batch_status
      FROM production_batch
     WHERE batch_id = p_batch_id
       FOR UPDATE;

    IF l_batch_status NOT IN ('PLANNED', 'CUTTING') THEN
      RAISE_APPLICATION_ERROR(-20111, 'Cuts can be recorded only for PLANNED or CUTTING batches.');
    END IF;

    SELECT product_id
      INTO l_pattern_product_id
      FROM pattern
     WHERE pattern_id = p_pattern_id;

    IF l_pattern_product_id <> p_product_id THEN
      RAISE_APPLICATION_ERROR(-20112, 'The selected pattern belongs to a different product.');
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20113, 'The batch or pattern was not found.');
    WHEN TOO_MANY_ROWS THEN
      RAISE_APPLICATION_ERROR(-20114, 'Batch or pattern lookup returned duplicate rows.');
    WHEN OTHERS THEN
      IF SQLCODE BETWEEN -20999 AND -20000 THEN
        RAISE;
      END IF;
      RAISE_APPLICATION_ERROR(-20119, 'Could not validate the cut context: ' || SQLERRM);
  END p_assert_cut_context;

  PROCEDURE pr_record_cut (
    p_cutting_run_ref       IN  cutting_run.cutting_run_ref%TYPE,
    p_batch_id              IN  cutting_run.batch_id%TYPE,
    p_roll_id               IN  cutting_run.roll_id%TYPE,
    p_pattern_id            IN  cutting_run.pattern_id%TYPE,
    p_material_issued_qty   IN  cutting_run.material_issued_qty%TYPE,
    p_product_yield_qty    IN  cutting_run.product_yield_qty%TYPE,
    p_recovered_offcut_qty IN  cutting_run.recovered_offcut_qty%TYPE,
    p_scrap_qty             IN  cutting_run.scrap_qty%TYPE,
    p_cut_units             IN  cutting_run.cut_units%TYPE,
    p_cutting_run_id_out    OUT cutting_run.cutting_run_id%TYPE
  )
  IS
    l_product_id production_batch.product_id%TYPE;
    l_available_qty material_roll.available_qty%TYPE;
    l_roll_status material_roll.roll_status%TYPE;
    l_scrap_limit_pct product.scrap_limit_pct%TYPE;
    l_scrap_pct wastage_alert.scrap_pct%TYPE;
    l_new_available material_roll.available_qty%TYPE;
    l_alert_ref wastage_alert.alert_ref%TYPE;
  BEGIN
    SAVEPOINT sp_record_cut;

    IF p_cutting_run_ref IS NULL THEN
      RAISE_APPLICATION_ERROR(-20120, 'A cutting run reference is required.');
    END IF;
    IF p_material_issued_qty IS NULL OR p_material_issued_qty <= 0 THEN
      RAISE_APPLICATION_ERROR(-20121, 'Material issued must be greater than zero.');
    END IF;
    IF p_product_yield_qty IS NULL OR p_recovered_offcut_qty IS NULL OR p_scrap_qty IS NULL
       OR p_product_yield_qty < 0 OR p_recovered_offcut_qty < 0 OR p_scrap_qty < 0
       OR p_product_yield_qty + p_recovered_offcut_qty + p_scrap_qty > p_material_issued_qty THEN
      RAISE_APPLICATION_ERROR(-20122, 'Yield, offcut, and scrap must be nonnegative and total no more than issued material.');
    END IF;
    IF p_cut_units IS NULL OR p_cut_units <= 0 THEN
      RAISE_APPLICATION_ERROR(-20123, 'Cut units must be greater than zero.');
    END IF;

    p_assert_cut_context(p_batch_id, p_pattern_id, l_product_id);

    SELECT available_qty, roll_status
      INTO l_available_qty, l_roll_status
      FROM material_roll
     WHERE roll_id = p_roll_id
       FOR UPDATE;

    IF l_roll_status <> 'OPEN' THEN
      RAISE_APPLICATION_ERROR(-20124, 'The selected material roll is not OPEN.');
    END IF;
    IF p_material_issued_qty > l_available_qty THEN
      RAISE_APPLICATION_ERROR(-20125, 'The material roll does not have enough available quantity.');
    END IF;

    SELECT scrap_limit_pct
      INTO l_scrap_limit_pct
      FROM product
     WHERE product_id = l_product_id;

    p_cutting_run_id_out := seq_cutting_run.NEXTVAL;
    INSERT INTO cutting_run (
      cutting_run_id, cutting_run_ref, batch_id, roll_id, pattern_id,
      cut_at, material_issued_qty, product_yield_qty, recovered_offcut_qty,
      scrap_qty, cut_units
    ) VALUES (
      p_cutting_run_id_out, p_cutting_run_ref, p_batch_id, p_roll_id, p_pattern_id,
      SYSTIMESTAMP, p_material_issued_qty, p_product_yield_qty, p_recovered_offcut_qty,
      p_scrap_qty, p_cut_units
    );

    l_new_available := l_available_qty - p_material_issued_qty;
    UPDATE material_roll
       SET available_qty = l_new_available,
           roll_status = CASE WHEN l_new_available = 0 THEN 'EMPTY' ELSE 'OPEN' END
     WHERE roll_id = p_roll_id;

    IF p_recovered_offcut_qty > 0 THEN
      INSERT INTO offcut (
        offcut_id, offcut_code, cutting_run_id, recovered_qty,
        reserved_qty, recovered_at, offcut_status
      ) VALUES (
        seq_offcut.NEXTVAL, 'OC-' || TO_CHAR(p_cutting_run_id_out),
        p_cutting_run_id_out, p_recovered_offcut_qty, 0,
        SYSTIMESTAMP, 'AVAILABLE'
      );
    END IF;

    UPDATE production_batch
       SET batch_status = 'CUTTING'
     WHERE batch_id = p_batch_id
       AND batch_status = 'PLANNED';

    l_scrap_pct := fn_cut_scrap_pct(p_material_issued_qty, p_scrap_qty);
    IF l_scrap_pct > l_scrap_limit_pct THEN
      l_alert_ref := f_alert_ref(p_cutting_run_id_out);
      INSERT INTO wastage_alert (
        wastage_alert_id, alert_ref, cutting_run_id, batch_id,
        scrap_pct, threshold_pct, created_at, alert_status
      ) VALUES (
        seq_wastage_alert.NEXTVAL, l_alert_ref,
        p_cutting_run_id_out, p_batch_id, l_scrap_pct,
        l_scrap_limit_pct, SYSTIMESTAMP, 'OPEN'
      );
    END IF;
  EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
      ROLLBACK TO sp_record_cut;
      RAISE_APPLICATION_ERROR(-20131, 'Cut reference or generated offcut/alert reference already exists.');
    WHEN NO_DATA_FOUND THEN
      ROLLBACK TO sp_record_cut;
      RAISE_APPLICATION_ERROR(-20132, 'Batch, roll, pattern, or product was not found.');
    WHEN OTHERS THEN
      ROLLBACK TO sp_record_cut;
      IF SQLCODE BETWEEN -20999 AND -20000 THEN
        RAISE;
      END IF;
      RAISE_APPLICATION_ERROR(-20139, 'Cut was not recorded; its changes were rolled back: ' || SQLERRM);
  END pr_record_cut;
END pkg_cutwise_workflow;
/
