-- Name: Dorcas Izabayo | Student ID: 28870 | Group: B (Tuesday)
-- Project: CutWise Project | Phase V
CREATE OR REPLACE FUNCTION fn_roll_inventory_value (
  p_roll_id IN material_roll.roll_id%TYPE
) RETURN NUMBER
AUTHID DEFINER
IS
  l_value NUMBER;
BEGIN
  SELECT available_qty * unit_cost
    INTO l_value
    FROM material_roll
   WHERE roll_id = p_roll_id;
  RETURN ROUND(l_value, 2);
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20061, 'Material roll was not found.');
  WHEN TOO_MANY_ROWS THEN
    RAISE_APPLICATION_ERROR(-20062, 'Roll identifier returned more than one row.');
  WHEN OTHERS THEN
    IF SQLCODE BETWEEN -20999 AND -20000 THEN
      RAISE;
    END IF;
    RAISE_APPLICATION_ERROR(-20069, 'Unable to calculate roll inventory value: ' || SQLERRM);
END fn_roll_inventory_value;
/
