-- Name: Dorcas Izabayo | Student ID: 28870 | Group: B (Tuesday)
-- Project: CutWise Project | Phase VI
SET PAGESIZE 50
SET LINESIZE 120

-- Half-open date range safely crosses December/January and leap years.
SELECT holiday_date, holiday_name, created_by, created_at
  FROM holidays
 WHERE holiday_date >= TRUNC(ADD_MONTHS(SYSDATE, 1), 'MM')
   AND holiday_date <  ADD_MONTHS(TRUNC(ADD_MONTHS(SYSDATE, 1), 'MM'), 1)
 ORDER BY holiday_date;
