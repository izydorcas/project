-- Name: Dorcas Izabayo | Student ID: 28870 | Group: B (Tuesday)
-- Project: CutWise Project | Phase VI
CREATE OR REPLACE FUNCTION fn_is_restricted_day (
  p_check_date IN DATE
) RETURN NUMBER
AUTHID DEFINER
IS
  l_weekday_offset PLS_INTEGER;
  l_holiday_count PLS_INTEGER;
BEGIN
  IF p_check_date IS NULL THEN
    RAISE_APPLICATION_ERROR(-20611, 'The date to check cannot be NULL.');
  END IF;

  -- ISO weeks always begin Monday; this does not depend on NLS_TERRITORY.
  l_weekday_offset := TRUNC(p_check_date) - TRUNC(p_check_date, 'IW');
  IF l_weekday_offset BETWEEN 0 AND 4 THEN
    RETURN 1;
  END IF;

  SELECT COUNT(*)
    INTO l_holiday_count
    FROM holidays
   WHERE holiday_date = TRUNC(p_check_date);
  RETURN CASE WHEN l_holiday_count > 0 THEN 1 ELSE 0 END;
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE BETWEEN -20999 AND -20000 THEN RAISE; END IF;
    RAISE_APPLICATION_ERROR(-20619, 'Unable to check the weekday and holiday policy: ' || SQLERRM);
END fn_is_restricted_day;
/
