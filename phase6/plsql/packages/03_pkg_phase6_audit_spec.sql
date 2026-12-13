-- Name: Dorcas Izabayo | Student ID: 28870 | Group: B (Tuesday)
-- Project: CutWise Project | Phase VI
CREATE OR REPLACE PACKAGE pkg_phase6_audit AUTHID DEFINER AS
  PROCEDURE p_check_policy(
    p_table_name IN VARCHAR2,
    p_operation  IN VARCHAR2
  );

  PROCEDURE p_log_allowed(
    p_table_name   IN VARCHAR2,
    p_operation    IN VARCHAR2,
    p_audit_id_out OUT phase6_audit_log.audit_id%TYPE
  );

  PROCEDURE p_update_allowed_rows(
    p_audit_id      IN phase6_audit_log.audit_id%TYPE,
    p_rows_affected IN PLS_INTEGER
  );
END pkg_phase6_audit;
/
