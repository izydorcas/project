-- Name: Dorcas Izabayo | Student ID: 28870 | Group: B (Tuesday)
-- Project: CutWise Project | Phase V
CREATE OR REPLACE FUNCTION fn_batch_remaining_units (
  p_batch_id IN production_batch.batch_id%TYPE
) RETURN production_batch.planned_units%TYPE
AUTHID DEFINER
IS
  l_remaining production_batch.planned_units%TYPE;
BEGIN
  SELECT planned_units - completed_units
    INTO l_remaining
    FROM production_batch
   WHERE batch_id = p_batch_id;
  RETURN l_remaining;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20071, 'Production batch was not found.');
  WHEN TOO_MANY_ROWS THEN
    RAISE_APPLICATION_ERROR(-20072, 'Batch identifier returned more than one row.');
  WHEN OTHERS THEN
    IF SQLCODE BETWEEN -20999 AND -20000 THEN
      RAISE;
    END IF;
    RAISE_APPLICATION_ERROR(-20079, 'Unable to calculate remaining units: ' || SQLERRM);
END fn_batch_remaining_units;
/
