-- Name: Dorcas Izabayo | Student ID: 28870 | Group: B (Tuesday)
-- Project: CutWise Project | Phase VI
SET SERVEROUTPUT ON
-- Creates clearly labeled temporary trace fixtures; run cleanup after both traces.
WHENEVER SQLERROR EXIT SQL.SQLCODE

DECLARE
  l_policy_date DATE := TRUNC(SYSDATE, 'IW') + 5;
  l_holiday_count PLS_INTEGER;
  l_material_type_id material_type.material_type_id%TYPE;
  l_product_id product.product_id%TYPE;
  l_pattern_id pattern.pattern_id%TYPE;
  l_roll_id material_roll.roll_id%TYPE;
  l_batch_id production_batch.batch_id%TYPE;
BEGIN
  SELECT COUNT(*) INTO l_holiday_count FROM material_type WHERE material_type_code = 'P6TRACE-MAT';
  IF l_holiday_count > 0 THEN
    RAISE_APPLICATION_ERROR(-20801, 'Trace fixtures already exist; clean them before setup.');
  END IF;
  LOOP
    SELECT COUNT(*) INTO l_holiday_count FROM holidays WHERE holiday_date = l_policy_date;
    EXIT WHEN l_holiday_count = 0;
    l_policy_date := l_policy_date + 7;
  END LOOP;
  pkg_phase6_policy.p_set_test_date(l_policy_date);

  l_material_type_id := seq_material_type.NEXTVAL;
  INSERT INTO material_type(material_type_id, material_type_code, material_name, material_kind, base_unit)
  VALUES (l_material_type_id, 'P6TRACE-MAT', 'Phase VI Trace Fixture Material', 'FABRIC', 'M');

  l_product_id := seq_product.NEXTVAL;
  INSERT INTO product(product_id, product_code, product_name, product_kind, scrap_limit_pct)
  VALUES (l_product_id, 'P6TRACE-PROD', 'Phase VI Trace Fixture Product', 'APPAREL', 10);

  l_pattern_id := seq_pattern.NEXTVAL;
  INSERT INTO pattern(pattern_id, pattern_code, version_no, product_id, effective_from)
  VALUES (l_pattern_id, 'P6TRACE-PAT', 1, l_product_id, TRUNC(SYSDATE));

  l_roll_id := seq_material_roll.NEXTVAL;
  INSERT INTO material_roll(roll_id, roll_code, material_type_id, received_on,
                            received_qty, available_qty, unit_cost, roll_status)
  VALUES (l_roll_id, 'P6TRACE-ROLL', l_material_type_id, TRUNC(SYSDATE), 10, 10, 1, 'OPEN');

  pr_create_batch('P6TRACE-BATCH', l_product_id, l_pattern_id, 50, TRUNC(SYSDATE), l_batch_id);
  pkg_phase6_policy.p_clear_test_date;
  COMMIT;
  DBMS_OUTPUT.PUT_LINE('Trace fixtures created with P6TRACE markers. They are not workshop records.');
EXCEPTION
  WHEN OTHERS THEN
    pkg_phase6_policy.p_clear_test_date;
    ROLLBACK;
    RAISE;
END;
/
