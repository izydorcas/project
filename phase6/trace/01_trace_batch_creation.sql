-- Name: Dorcas Izabayo | Student ID: 28870 | Group: B (Tuesday)
-- Project: CutWise Project | Phase VI
SET SERVEROUTPUT ON
-- Run in a dedicated SQL*Plus session; locate the trace file in V$DIAG_INFO.
WHENEVER SQLERROR EXIT SQL.SQLCODE
ALTER SESSION SET tracefile_identifier = 'P6_BATCH_CREATE';

DECLARE
  l_policy_date DATE := TRUNC(SYSDATE, 'IW') + 5;
  l_holiday_count PLS_INTEGER;
  l_product_id product.product_id%TYPE;
  l_pattern_id pattern.pattern_id%TYPE;
  l_batch_id production_batch.batch_id%TYPE;
BEGIN
  LOOP
    SELECT COUNT(*) INTO l_holiday_count FROM holidays WHERE holiday_date = l_policy_date;
    EXIT WHEN l_holiday_count = 0;
    l_policy_date := l_policy_date + 7;
  END LOOP;
  pkg_phase6_policy.p_set_test_date(l_policy_date);
  SELECT product_id INTO l_product_id FROM product WHERE product_code = 'P6TRACE-PROD';
  SELECT pattern_id INTO l_pattern_id FROM pattern WHERE pattern_code = 'P6TRACE-PAT' AND version_no = 1;

  DBMS_SESSION.SESSION_TRACE_ENABLE(waits => TRUE, binds => TRUE);
  pr_create_batch(
    'P6TRACE-BATCH-' || TO_CHAR(SYSTIMESTAMP,'HH24MISSFF3'),
    l_product_id, l_pattern_id, 50, TRUNC(SYSDATE), l_batch_id
  );
  ROLLBACK;
  DBMS_SESSION.SESSION_TRACE_DISABLE;
  pkg_phase6_policy.p_clear_test_date;
  DBMS_OUTPUT.PUT_LINE('Traced batch-creation transaction; fixture changes rolled back.');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_SESSION.SESSION_TRACE_DISABLE;
    pkg_phase6_policy.p_clear_test_date;
    ROLLBACK;
    RAISE;
END;
/

SELECT value AS session_trace_file
  FROM v$diag_info
 WHERE name = 'Default Trace File';
