-- Name: Dorcas Izabayo | Student ID: 28870 | Group: B (Tuesday)
-- Project: CutWise Project | Phase VI
CREATE OR REPLACE PACKAGE pkg_phase6_policy AUTHID DEFINER AS
  FUNCTION fn_policy_date RETURN DATE;

  -- Test-only session override. Do not grant EXECUTE to employee roles.
  PROCEDURE p_set_test_date(p_date IN DATE);
  PROCEDURE p_clear_test_date;
END pkg_phase6_policy;
/
