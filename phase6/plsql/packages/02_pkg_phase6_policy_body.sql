-- Name: Dorcas Izabayo | Student ID: 28870 | Group: B (Tuesday)
-- Project: CutWise Project | Phase VI
CREATE OR REPLACE PACKAGE BODY pkg_phase6_policy AS
  g_test_date DATE;

  FUNCTION fn_policy_date RETURN DATE IS
  BEGIN
    RETURN TRUNC(NVL(g_test_date, SYSDATE));
  EXCEPTION
    WHEN OTHERS THEN
      RAISE_APPLICATION_ERROR(-20601, 'Unable to determine the policy date.');
  END fn_policy_date;

  PROCEDURE p_set_test_date(p_date IN DATE) IS
  BEGIN
    IF p_date IS NULL THEN
      RAISE_APPLICATION_ERROR(-20602, 'A test date is required.');
    END IF;
    g_test_date := TRUNC(p_date);
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE BETWEEN -20999 AND -20000 THEN RAISE; END IF;
      RAISE_APPLICATION_ERROR(-20609, 'Unable to set the session test date.');
  END p_set_test_date;

  PROCEDURE p_clear_test_date IS
  BEGIN
    g_test_date := NULL;
  EXCEPTION
    WHEN OTHERS THEN
      RAISE_APPLICATION_ERROR(-20610, 'Unable to clear the session test date.');
  END p_clear_test_date;
END pkg_phase6_policy;
/
