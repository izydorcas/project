-- Name: Dorcas Izabayo | Student ID: 28870 | Group: B (Tuesday)
-- Project: CutWise Project | Phase VI
SET SERVEROUTPUT ON
-- Remove only the explicitly labeled trace fixtures after both TKPROF runs.
WHENEVER SQLERROR EXIT SQL.SQLCODE

DECLARE
  l_policy_date DATE := TRUNC(SYSDATE, 'IW') + 5;
  l_holiday_count PLS_INTEGER;
BEGIN
  LOOP
    SELECT COUNT(*) INTO l_holiday_count FROM holidays WHERE holiday_date = l_policy_date;
    EXIT WHEN l_holiday_count = 0;
    l_policy_date := l_policy_date + 7;
  END LOOP;
  pkg_phase6_policy.p_set_test_date(l_policy_date);
  DELETE FROM production_batch WHERE batch_code = 'P6TRACE-BATCH';
  DELETE FROM material_roll WHERE roll_code = 'P6TRACE-ROLL';
  DELETE FROM pattern WHERE pattern_code = 'P6TRACE-PAT';
  DELETE FROM product WHERE product_code = 'P6TRACE-PROD';
  DELETE FROM material_type WHERE material_type_code = 'P6TRACE-MAT';
  pkg_phase6_policy.p_clear_test_date;
  COMMIT;
  DBMS_OUTPUT.PUT_LINE('P6TRACE fixtures removed. Audit rows are intentionally retained.');
EXCEPTION
  WHEN OTHERS THEN
    pkg_phase6_policy.p_clear_test_date;
    ROLLBACK;
    RAISE;
END;
/
