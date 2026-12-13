-- Name: Dorcas Izabayo | Student ID: 28870 | Group: B (Tuesday)
-- Project: CutWise Project | Phase VI
-- Run as a user with CUTWISE_HOLIDAY_ADMIN_ROLE after checking the official calendar.
-- Supply only a verified public holiday; this script intentionally has no sample date.
SET DEFINE OFF
VARIABLE b_holiday_date VARCHAR2(10)
VARIABLE b_holiday_name VARCHAR2(100)
PROMPT Set :b_holiday_date to YYYY-MM-DD and :b_holiday_name to the verified label.
INSERT INTO holidays (holiday_date, holiday_name, created_by)
VALUES (TO_DATE(:b_holiday_date, 'YYYY-MM-DD'), :b_holiday_name,
        SYS_CONTEXT('USERENV','SESSION_USER'));
