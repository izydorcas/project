-- Name: Dorcas Izabayo | Student ID: 28870 | Group: B (Tuesday)
-- Project: CutWise Project | Phase VI
SET SERVEROUTPUT ON
-- Run in a second dedicated SQL*Plus session; locate this trace in V$DIAG_INFO.
WHENEVER SQLERROR EXIT SQL.SQLCODE
ALTER SESSION SET tracefile_identifier = 'P6_CUT_WORKFLOW';

DECLARE
  l_policy_date DATE := TRUNC(SYSDATE, 'IW') + 5;
  l_holiday_count PLS_INTEGER;
  l_batch_id production_batch.batch_id%TYPE;
  l_roll_id material_roll.roll_id%TYPE;
  l_pattern_id pattern.pattern_id%TYPE;
  l_cut_id cutting_run.cutting_run_id%TYPE;
BEGIN
  LOOP
    SELECT COUNT(*) INTO l_holiday_count FROM holidays WHERE holiday_date = l_policy_date;
    EXIT WHEN l_holiday_count = 0;
    l_policy_date := l_policy_date + 7;
  END LOOP;
  pkg_phase6_policy.p_set_test_date(l_policy_date);
  SELECT batch_id INTO l_batch_id FROM production_batch WHERE batch_code = 'P6TRACE-BATCH';
  SELECT roll_id INTO l_roll_id FROM material_roll WHERE roll_code = 'P6TRACE-ROLL';
  SELECT pattern_id INTO l_pattern_id FROM pattern WHERE pattern_code = 'P6TRACE-PAT' AND version_no = 1;

  DBMS_SESSION.SESSION_TRACE_ENABLE(waits => TRUE, binds => TRUE);
  pkg_cutwise_workflow.pr_record_cut(
    'P6TRACE-CUT-' || TO_CHAR(SYSTIMESTAMP,'HH24MISSFF3'),
    l_batch_id, l_roll_id, l_pattern_id, 2, 1.5, 0.25, 0.25, 1, l_cut_id
  );
  ROLLBACK;
  DBMS_SESSION.SESSION_TRACE_DISABLE;
  pkg_phase6_policy.p_clear_test_date;
  DBMS_OUTPUT.PUT_LINE('Traced cutting workflow; fixture changes rolled back.');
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
