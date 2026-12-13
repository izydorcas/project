-- Name: Dorcas Izabayo | Student ID: 28870 | Group: B (Tuesday)
-- Project: CutWise Project | Phase VI
CREATE OR REPLACE PACKAGE BODY pkg_phase6_audit AS
  PROCEDURE p_write(
    p_table_name    IN VARCHAR2,
    p_operation     IN VARCHAR2,
    p_result        IN VARCHAR2,
    p_policy_date   IN DATE,
    p_rows_affected IN PLS_INTEGER,
    p_audit_id_out OUT phase6_audit_log.audit_id%TYPE
  ) IS
    PRAGMA AUTONOMOUS_TRANSACTION;
    l_audit_id phase6_audit_log.audit_id%TYPE := seq_phase6_audit_log.NEXTVAL;
  BEGIN
    INSERT INTO phase6_audit_log (
      audit_id, database_user, event_time, policy_date,
      table_name, operation, result, rows_affected
    ) VALUES (
      l_audit_id,
      SYS_CONTEXT('USERENV', 'SESSION_USER'), SYSTIMESTAMP, p_policy_date,
      UPPER(p_table_name), UPPER(p_operation), UPPER(p_result), p_rows_affected
    );
    COMMIT;
    p_audit_id_out := l_audit_id;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      RAISE_APPLICATION_ERROR(-20620, 'Audit logging failed; the data change was stopped.');
  END p_write;

  PROCEDURE p_check_policy(
    p_table_name IN VARCHAR2,
    p_operation  IN VARCHAR2
  ) IS
    l_policy_date DATE;
    l_audit_id phase6_audit_log.audit_id%TYPE;
  BEGIN
    IF p_table_name IS NULL OR p_operation IS NULL OR p_operation NOT IN ('INSERT','UPDATE','DELETE') THEN
      RAISE_APPLICATION_ERROR(-20621, 'Invalid table or DML operation in the audit policy.');
    END IF;

    l_policy_date := pkg_phase6_policy.fn_policy_date;
    IF fn_is_restricted_day(l_policy_date) = 1 THEN
      p_write(p_table_name, p_operation, 'DENIED', l_policy_date, NULL, l_audit_id);
      RAISE_APPLICATION_ERROR(
        -20622,
        'DML denied: CutWise data can be changed only on a non-holiday Saturday or Sunday.'
      );
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE BETWEEN -20999 AND -20000 THEN RAISE; END IF;
      RAISE_APPLICATION_ERROR(-20629, 'Unable to apply the CutWise DML policy: ' || SQLERRM);
  END p_check_policy;

  PROCEDURE p_log_allowed(
    p_table_name    IN VARCHAR2,
    p_operation     IN VARCHAR2,
    p_audit_id_out  OUT phase6_audit_log.audit_id%TYPE
  ) IS
  BEGIN
    p_write(p_table_name, p_operation, 'ALLOWED',
            pkg_phase6_policy.fn_policy_date, NULL, p_audit_id_out);
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE BETWEEN -20999 AND -20000 THEN RAISE; END IF;
      RAISE_APPLICATION_ERROR(-20630, 'Unable to save the allowed DML audit event.');
  END p_log_allowed;

  PROCEDURE p_update_allowed_rows(
    p_audit_id IN phase6_audit_log.audit_id%TYPE,
    p_rows_affected IN PLS_INTEGER
  ) IS
    PRAGMA AUTONOMOUS_TRANSACTION;
  BEGIN
    UPDATE phase6_audit_log
       SET rows_affected = p_rows_affected
     WHERE audit_id = p_audit_id
       AND result = 'ALLOWED';
    IF SQL%ROWCOUNT <> 1 THEN
      RAISE_APPLICATION_ERROR(-20631, 'Allowed audit event was not found for row-count update.');
    END IF;
    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      IF SQLCODE BETWEEN -20999 AND -20000 THEN RAISE; END IF;
      RAISE_APPLICATION_ERROR(-20632, 'Unable to update the audit row count.');
  END p_update_allowed_rows;
END pkg_phase6_audit;
/
