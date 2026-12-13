-- Name: Dorcas Izabayo | Student ID: 28870 | Group: B (Tuesday)
-- Project: CutWise Project | Phase VI
SET SERVEROUTPUT ON
WHENEVER SQLERROR EXIT SQL.SQLCODE
SPOOL tests/results/phase6_function_results.txt
SELECT SYS_CONTEXT('USERENV','CON_NAME') pdb_name,
       SYS_CONTEXT('USERENV','SESSION_USER') database_user FROM dual;

DECLARE
  l_monday DATE := TRUNC(SYSDATE, 'IW');
  l_saturday DATE := TRUNC(SYSDATE, 'IW') + 5;
  l_holiday_date DATE := TRUNC(SYSDATE, 'IW') + 6;
  l_exists PLS_INTEGER;
BEGIN
  SAVEPOINT sp_p6_date_test;

  SELECT COUNT(*) INTO l_exists FROM holidays WHERE holiday_date IN (l_saturday, l_holiday_date);
  WHILE l_exists > 0 LOOP
    l_saturday := l_saturday + 7;
    l_holiday_date := l_holiday_date + 7;
    SELECT COUNT(*) INTO l_exists FROM holidays WHERE holiday_date IN (l_saturday, l_holiday_date);
  END LOOP;

  pkg_phase6_policy.p_set_test_date(l_monday);
  IF fn_is_restricted_day(pkg_phase6_policy.fn_policy_date) <> 1 THEN
    RAISE_APPLICATION_ERROR(-20701, 'FAIL: simulated Monday must be restricted.');
  END IF;
  DBMS_OUTPUT.PUT_LINE('PASS: weekday is restricted.');

  pkg_phase6_policy.p_set_test_date(l_saturday);
  IF fn_is_restricted_day(pkg_phase6_policy.fn_policy_date) <> 0 THEN
    RAISE_APPLICATION_ERROR(-20702, 'FAIL: non-holiday Saturday must be allowed.');
  END IF;
  DBMS_OUTPUT.PUT_LINE('PASS: non-holiday weekend is allowed.');

  INSERT INTO holidays (holiday_date, holiday_name, created_by)
  VALUES (l_holiday_date, 'P6 TEST ONLY', SYS_CONTEXT('USERENV','SESSION_USER'));
  pkg_phase6_policy.p_set_test_date(l_holiday_date);
  IF fn_is_restricted_day(pkg_phase6_policy.fn_policy_date) <> 1 THEN
    RAISE_APPLICATION_ERROR(-20703, 'FAIL: configured holiday must be restricted.');
  END IF;
  DBMS_OUTPUT.PUT_LINE('PASS: configured holiday is restricted.');

  pkg_phase6_policy.p_clear_test_date;
  ROLLBACK TO sp_p6_date_test;
EXCEPTION
  WHEN OTHERS THEN
    pkg_phase6_policy.p_clear_test_date;
    ROLLBACK TO sp_p6_date_test;
    RAISE;
END;
/
SPOOL OFF
