-- Name: Dorcas Izabayo | Student ID: 28870 | Group: B (Tuesday)
-- Project: CutWise Project | Phase V
CREATE OR REPLACE PROCEDURE pr_sync_roll_statuses (
  p_rows_updated_in_out IN OUT PLS_INTEGER
)
AUTHID DEFINER
IS
  CURSOR c_rolls_to_sync IS
    SELECT roll_id
      FROM material_roll
     WHERE roll_status <> 'HOLD'
       AND ((available_qty = 0 AND roll_status <> 'EMPTY')
         OR (available_qty > 0 AND roll_status <> 'OPEN'));

  TYPE t_roll_ids IS TABLE OF material_roll.roll_id%TYPE;
  l_roll_ids t_roll_ids;
  c_fetch_limit CONSTANT PLS_INTEGER := 200;
  l_initial_count PLS_INTEGER := p_rows_updated_in_out;
BEGIN
  SAVEPOINT sp_sync_roll_statuses;
  IF p_rows_updated_in_out IS NULL OR p_rows_updated_in_out < 0 THEN
    RAISE_APPLICATION_ERROR(-20241, 'The incoming updated-row count must be zero or greater.');
  END IF;
  OPEN c_rolls_to_sync;
  LOOP
    FETCH c_rolls_to_sync BULK COLLECT INTO l_roll_ids LIMIT c_fetch_limit;
    EXIT WHEN l_roll_ids.COUNT = 0;

    FORALL i IN 1 .. l_roll_ids.COUNT
      UPDATE material_roll
         SET roll_status = CASE WHEN available_qty = 0 THEN 'EMPTY' ELSE 'OPEN' END
       WHERE roll_id = l_roll_ids(i)
         AND roll_status <> 'HOLD';

    p_rows_updated_in_out := p_rows_updated_in_out + SQL%ROWCOUNT;
  END LOOP;
  CLOSE c_rolls_to_sync;
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK TO sp_sync_roll_statuses;
    p_rows_updated_in_out := l_initial_count;
    IF c_rolls_to_sync%ISOPEN THEN
      CLOSE c_rolls_to_sync;
    END IF;
    IF SQLCODE BETWEEN -20999 AND -20000 THEN
      RAISE;
    END IF;
    RAISE_APPLICATION_ERROR(-20249, 'Roll status synchronization failed: ' || SQLERRM);
END pr_sync_roll_statuses;
/
