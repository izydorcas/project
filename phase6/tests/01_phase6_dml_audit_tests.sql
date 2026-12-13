-- Name: Dorcas Izabayo | Student ID: 28870 | Group: B (Tuesday)
-- Project: CutWise Project | Phase VI
SET SERVEROUTPUT ON
SET FEEDBACK ON
SET PAGESIZE 80
SET LINESIZE 160
WHENEVER SQLERROR EXIT SQL.SQLCODE
SPOOL tests/results/phase6_dml_audit_results.txt

PROMPT Run as DORCAS_ADMIN in an isolated session; all fixture DML is rolled back.
SELECT SYS_CONTEXT('USERENV','CON_NAME') pdb_name,
       SYS_CONTEXT('USERENV','SESSION_USER') database_user
  FROM dual;

DECLARE
  l_stamp VARCHAR2(20) := TO_CHAR(SYSTIMESTAMP, 'YYMMDDHH24MISSFF3');
  l_weekday DATE := TRUNC(SYSDATE, 'IW') + 1;
  l_saturday DATE := TRUNC(SYSDATE, 'IW') + 5;
  l_holiday_date DATE := TRUNC(SYSDATE, 'IW') + 6;
  l_type_id material_type.material_type_id%TYPE;
  l_roll_id material_roll.roll_id%TYPE;
  l_count PLS_INTEGER := 0;
  l_exists PLS_INTEGER;
  l_error_code PLS_INTEGER;
  l_test_started TIMESTAMP WITH TIME ZONE := SYSTIMESTAMP;

  PROCEDURE assert_true(p_condition BOOLEAN, p_message VARCHAR2) IS
  BEGIN
    IF p_condition IS NULL OR NOT p_condition THEN
      RAISE_APPLICATION_ERROR(-20710, 'FAIL: ' || p_message);
    END IF;
    DBMS_OUTPUT.PUT_LINE('PASS: ' || p_message);
  END;
BEGIN
  SAVEPOINT sp_p6_dml_tests;

  SELECT COUNT(*) INTO l_exists FROM holidays WHERE holiday_date IN (l_saturday, l_holiday_date);
  WHILE l_exists > 0 LOOP
    l_saturday := l_saturday + 7;
    l_holiday_date := l_holiday_date + 7;
    SELECT COUNT(*) INTO l_exists FROM holidays WHERE holiday_date IN (l_saturday, l_holiday_date);
  END LOOP;

  -- Weekday INSERT must be denied and independently committed to the audit log.
  pkg_phase6_policy.p_set_test_date(l_weekday);
  l_error_code := 0;
  BEGIN
    INSERT INTO material_type(material_type_id, material_type_code, material_name,
                              material_kind, base_unit)
    VALUES (seq_material_type.NEXTVAL, 'P6D' || l_stamp, 'P6 Denied ' || l_stamp,
            'FABRIC', 'M');
  EXCEPTION WHEN OTHERS THEN l_error_code := SQLCODE;
  END;
  assert_true(l_error_code = -20622, 'weekday INSERT is denied with a clear policy error');

  -- Weekend INSERT is permitted. The compound trigger records row count for the roll.
  pkg_phase6_policy.p_set_test_date(l_saturday);
  l_type_id := seq_material_type.NEXTVAL;
  INSERT INTO material_type(material_type_id, material_type_code, material_name,
                            material_kind, base_unit)
  VALUES (l_type_id, 'P6A' || l_stamp, 'P6 Allowed ' || l_stamp, 'FABRIC', 'M');
  l_roll_id := seq_material_roll.NEXTVAL;
  INSERT INTO material_roll(roll_id, roll_code, material_type_id, received_on,
                            received_qty, available_qty, unit_cost, roll_status)
  VALUES (l_roll_id, 'P6R' || l_stamp, l_type_id, TRUNC(SYSDATE),
          10, 10, 1, 'OPEN');
  DBMS_OUTPUT.PUT_LINE('PASS: non-holiday Saturday INSERTs succeeded.');

  -- Both UPDATE and DELETE attempts on a weekday are denied before touching the row.
  pkg_phase6_policy.p_set_test_date(l_weekday);
  l_error_code := 0;
  BEGIN
    UPDATE material_roll SET roll_status = 'HOLD' WHERE roll_id = l_roll_id;
  EXCEPTION WHEN OTHERS THEN l_error_code := SQLCODE;
  END;
  assert_true(l_error_code = -20622, 'weekday UPDATE is denied with a clear policy error');

  l_error_code := 0;
  BEGIN
    DELETE FROM material_roll WHERE roll_id = l_roll_id;
  EXCEPTION WHEN OTHERS THEN l_error_code := SQLCODE;
  END;
  assert_true(l_error_code = -20622, 'weekday DELETE is denied with a clear policy error');

  INSERT INTO holidays(holiday_date, holiday_name, created_by)
  VALUES (l_holiday_date, 'P6 TEST ONLY', SYS_CONTEXT('USERENV','SESSION_USER'));
  pkg_phase6_policy.p_set_test_date(l_holiday_date);
  l_error_code := 0;
  BEGIN
    INSERT INTO material_type(material_type_id, material_type_code, material_name,
                              material_kind, base_unit)
    VALUES (seq_material_type.NEXTVAL, 'P6H' || l_stamp, 'P6 Holiday ' || l_stamp,
            'FABRIC', 'M');
  EXCEPTION WHEN OTHERS THEN l_error_code := SQLCODE;
  END;
  assert_true(l_error_code = -20622, 'configured holiday INSERT is denied');

  pkg_phase6_policy.p_clear_test_date;

  -- Audit rows are autonomous: they remain after the fixture transaction rolls back.
  ROLLBACK TO sp_p6_dml_tests;
  SELECT COUNT(*) INTO l_count FROM phase6_audit_log
   WHERE database_user = SYS_CONTEXT('USERENV','SESSION_USER')
     AND event_time >= l_test_started
     AND table_name = 'MATERIAL_TYPE' AND operation = 'INSERT' AND result = 'DENIED';
  assert_true(l_count = 2, 'weekday and holiday INSERT denials remain in the audit log');

  SELECT COUNT(*) INTO l_count FROM phase6_audit_log
   WHERE database_user = SYS_CONTEXT('USERENV','SESSION_USER')
     AND event_time >= l_test_started
     AND table_name = 'MATERIAL_TYPE' AND operation = 'INSERT' AND result = 'ALLOWED';
  assert_true(l_count = 1, 'allowed weekend INSERT is logged with the DB user');

  SELECT COUNT(*) INTO l_count FROM phase6_audit_log
   WHERE database_user = SYS_CONTEXT('USERENV','SESSION_USER')
     AND event_time >= l_test_started
     AND table_name = 'MATERIAL_ROLL' AND operation = 'INSERT'
     AND result = 'ALLOWED' AND rows_affected = 1;
  assert_true(l_count = 1, 'compound trigger audit records its affected-row count');

  SELECT COUNT(*) INTO l_count FROM phase6_audit_log
   WHERE database_user = SYS_CONTEXT('USERENV','SESSION_USER')
     AND event_time >= l_test_started
     AND table_name = 'MATERIAL_ROLL' AND operation IN ('UPDATE','DELETE')
     AND result = 'DENIED';
  assert_true(l_count = 2, 'weekday UPDATE and DELETE denials remain in the audit log');
  DBMS_OUTPUT.PUT_LINE('PASS: test fixture data rolled back; autonomous audit evidence remains.');
EXCEPTION
  WHEN OTHERS THEN
    pkg_phase6_policy.p_clear_test_date;
    ROLLBACK TO sp_p6_dml_tests;
    DBMS_OUTPUT.PUT_LINE('FAIL: ' || SQLCODE || ' ' || SQLERRM);
    RAISE;
END;
/

SPOOL OFF
