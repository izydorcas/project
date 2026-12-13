-- Name: Dorcas Izabayo | Student ID: 28870 | Group: B (Tuesday)
-- Project: CutWise Project | Phase V
CREATE OR REPLACE FUNCTION fn_cut_scrap_pct (
  p_material_issued IN cutting_run.material_issued_qty%TYPE,
  p_scrap_qty       IN cutting_run.scrap_qty%TYPE
) RETURN NUMBER
AUTHID DEFINER
IS
  l_pct NUMBER;
BEGIN
  IF p_material_issued IS NULL OR p_material_issued <= 0 THEN
    RAISE_APPLICATION_ERROR(-20051, 'Material issued must be greater than zero.');
  END IF;
  IF p_scrap_qty IS NULL OR p_scrap_qty < 0 OR p_scrap_qty > p_material_issued THEN
    RAISE_APPLICATION_ERROR(-20052, 'Scrap must be between zero and material issued.');
  END IF;

  l_pct := ROUND(100 * p_scrap_qty / p_material_issued, 2);
  RETURN l_pct;
EXCEPTION
  WHEN VALUE_ERROR THEN
    RAISE_APPLICATION_ERROR(-20053, 'Scrap percentage could not be calculated from these values.');
  WHEN OTHERS THEN
    IF SQLCODE BETWEEN -20999 AND -20000 THEN
      RAISE;
    END IF;
    RAISE_APPLICATION_ERROR(-20059, 'Unable to calculate scrap percentage: ' || SQLERRM);
END fn_cut_scrap_pct;
/
