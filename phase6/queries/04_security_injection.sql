-- Name: Dorcas Izabayo | Student ID: 28870 | Group: B (Tuesday)
-- Project: CutWise Project | Phase VI
-- This review query confirms the app-owned business logic uses static SQL.
SELECT name, type, line, text
  FROM user_source
 WHERE name IN ('FN_IS_RESTRICTED_DAY','PKG_PHASE6_POLICY','PKG_PHASE6_AUDIT')
   AND UPPER(text) LIKE '%EXECUTE IMMEDIATE%'
 ORDER BY name, type, line;

PROMPT Expected result: no rows. User input is compared as a bound value in static SQL.
