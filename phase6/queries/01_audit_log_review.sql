-- Name: Dorcas Izabayo | Student ID: 28870 | Group: B (Tuesday)
-- Project: CutWise Project | Phase VI
SET PAGESIZE 100
SET LINESIZE 180
COLUMN database_user FORMAT A24
COLUMN table_name FORMAT A30
COLUMN operation FORMAT A10
COLUMN result FORMAT A10

SELECT audit_id, database_user, event_time, policy_date,
       table_name, operation, result, rows_affected
  FROM phase6_audit_log
 ORDER BY event_time DESC, audit_id DESC;
