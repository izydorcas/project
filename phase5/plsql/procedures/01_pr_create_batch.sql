-- Name: Dorcas Izabayo | Student ID: 28870 | Group: B (Tuesday)
-- Project: CutWise Project | Phase V
CREATE OR REPLACE PROCEDURE pr_create_batch (
  p_batch_code         IN  production_batch.batch_code%TYPE,
  p_product_id         IN  production_batch.product_id%TYPE,
  p_default_pattern_id IN  production_batch.default_pattern_id%TYPE,
  p_planned_units      IN  production_batch.planned_units%TYPE,
  p_started_on         IN  production_batch.started_on%TYPE,
  p_batch_id_out       OUT production_batch.batch_id%TYPE
)
AUTHID DEFINER
IS
BEGIN
  SAVEPOINT sp_create_batch;

  IF p_batch_code IS NULL OR TRIM(p_batch_code) IS NULL THEN
    RAISE_APPLICATION_ERROR(-20201, 'Batch code is required.');
  END IF;
  IF p_planned_units IS NULL OR p_planned_units <= 0 THEN
    RAISE_APPLICATION_ERROR(-20202, 'Planned units must be greater than zero.');
  END IF;
  IF p_started_on IS NULL THEN
    RAISE_APPLICATION_ERROR(-20203, 'Batch start date is required.');
  END IF;

  p_batch_id_out := seq_production_batch.NEXTVAL;
  INSERT INTO production_batch (
    batch_id, batch_code, product_id, default_pattern_id,
    planned_units, completed_units, unit_cost, started_on, batch_status
  ) VALUES (
    p_batch_id_out, TRIM(p_batch_code), p_product_id, p_default_pattern_id,
    p_planned_units, 0, NULL, p_started_on, 'PLANNED'
  );
EXCEPTION
  WHEN DUP_VAL_ON_INDEX THEN
    ROLLBACK TO sp_create_batch;
    RAISE_APPLICATION_ERROR(-20211, 'That batch code already exists.');
  WHEN NO_DATA_FOUND THEN
    ROLLBACK TO sp_create_batch;
    RAISE_APPLICATION_ERROR(-20212, 'The selected product or default pattern was not found.');
  WHEN OTHERS THEN
    ROLLBACK TO sp_create_batch;
    IF SQLCODE BETWEEN -20999 AND -20000 THEN
      RAISE;
    END IF;
    IF SQLCODE = -2291 THEN
      RAISE_APPLICATION_ERROR(-20213, 'The selected product or default pattern does not exist.');
    END IF;
    RAISE_APPLICATION_ERROR(-20219, 'Batch was not created; its changes were rolled back: ' || SQLERRM);
END pr_create_batch;
/
