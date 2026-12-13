-- Name: Dorcas Izabayo | Student ID: 28870 | Group: B (Tuesday)
-- Project: CutWise Project | Phase VI
-- Compound trigger carries one statement's action and row count across timing sections.
CREATE OR REPLACE TRIGGER trg_p6_material_roll_audit
FOR INSERT OR UPDATE OR DELETE ON material_roll
COMPOUND TRIGGER
  g_operation VARCHAR2(6);
  g_rows_affected PLS_INTEGER := 0;
  g_audit_id phase6_audit_log.audit_id%TYPE;

  BEFORE STATEMENT IS
  BEGIN
    IF INSERTING THEN
      g_operation := 'INSERT';
    ELSIF UPDATING THEN
      g_operation := 'UPDATE';
    ELSE
      g_operation := 'DELETE';
    END IF;
    pkg_phase6_audit.p_check_policy('MATERIAL_ROLL', g_operation);
    pkg_phase6_audit.p_log_allowed('MATERIAL_ROLL', g_operation, g_audit_id);
  END BEFORE STATEMENT;

  AFTER EACH ROW IS
  BEGIN
    g_rows_affected := g_rows_affected + 1;
  END AFTER EACH ROW;

  AFTER STATEMENT IS
  BEGIN
    pkg_phase6_audit.p_update_allowed_rows(g_audit_id, g_rows_affected);
  END AFTER STATEMENT;
END trg_p6_material_roll_audit;
/
