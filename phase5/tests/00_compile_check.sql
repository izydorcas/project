-- Name: Dorcas Izabayo | Student ID: 28870 | Group: B (Tuesday)
-- Project: CutWise Project | Phase V
SET PAGESIZE 100
SET LINESIZE 160
SET FEEDBACK ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

PROMPT Phase V compiler errors (this query must return no rows)
SELECT name, type, line, position, text
  FROM user_errors
 WHERE name IN (
   'FN_CUT_SCRAP_PCT', 'FN_ROLL_INVENTORY_VALUE',
   'FN_BATCH_REMAINING_UNITS', 'PKG_CUTWISE_WORKFLOW',
   'PR_CREATE_BATCH', 'PR_LOG_ASSEMBLY_EVENT', 'PR_SYNC_ROLL_STATUSES'
 )
 ORDER BY name, sequence;

PROMPT Phase V object status (eight rows should be VALID)
SELECT object_name, object_type, status
  FROM user_objects
 WHERE object_name IN (
   'FN_CUT_SCRAP_PCT', 'FN_ROLL_INVENTORY_VALUE',
   'FN_BATCH_REMAINING_UNITS', 'PKG_CUTWISE_WORKFLOW',
   'PR_CREATE_BATCH', 'PR_LOG_ASSEMBLY_EVENT', 'PR_SYNC_ROLL_STATUSES'
 )
   AND object_type IN ('FUNCTION', 'PROCEDURE', 'PACKAGE', 'PACKAGE BODY')
 ORDER BY object_name, object_type;

DECLARE
  l_invalid_count PLS_INTEGER;
  l_object_count PLS_INTEGER;
BEGIN
  SELECT COUNT(*)
    INTO l_invalid_count
    FROM user_objects
   WHERE object_name IN (
     'FN_CUT_SCRAP_PCT', 'FN_ROLL_INVENTORY_VALUE',
     'FN_BATCH_REMAINING_UNITS', 'PKG_CUTWISE_WORKFLOW',
     'PR_CREATE_BATCH', 'PR_LOG_ASSEMBLY_EVENT', 'PR_SYNC_ROLL_STATUSES'
   )
     AND object_type IN ('FUNCTION', 'PROCEDURE', 'PACKAGE', 'PACKAGE BODY')
     AND status <> 'VALID';

  SELECT COUNT(*)
    INTO l_object_count
    FROM user_objects
   WHERE object_name IN (
     'FN_CUT_SCRAP_PCT', 'FN_ROLL_INVENTORY_VALUE',
     'FN_BATCH_REMAINING_UNITS', 'PKG_CUTWISE_WORKFLOW',
     'PR_CREATE_BATCH', 'PR_LOG_ASSEMBLY_EVENT', 'PR_SYNC_ROLL_STATUSES'
   )
     AND object_type IN ('FUNCTION', 'PROCEDURE', 'PACKAGE', 'PACKAGE BODY');

  IF l_object_count <> 8 OR l_invalid_count <> 0 THEN
    RAISE_APPLICATION_ERROR(-20301, 'Phase V compile check failed: expected eight VALID objects.');
  END IF;
  DBMS_OUTPUT.PUT_LINE('PASS: all eight Phase V object entries are VALID.');
END;
/
