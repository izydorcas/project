-- Name: Dorcas Izabayo | Student ID: 28870 | Group: B (Tuesday)
-- Project: CutWise Project | Phase VI
-- Holiday administration is role-protected, not weekday-blocked; record each change.
CREATE OR REPLACE TRIGGER trg_p6_holidays_audit
AFTER INSERT OR UPDATE OR DELETE ON holidays
DECLARE
  l_audit_id phase6_audit_log.audit_id%TYPE;
BEGIN
  IF INSERTING THEN
    pkg_phase6_audit.p_log_allowed('HOLIDAYS','INSERT',l_audit_id);
  ELSIF UPDATING THEN
    pkg_phase6_audit.p_log_allowed('HOLIDAYS','UPDATE',l_audit_id);
  ELSE
    pkg_phase6_audit.p_log_allowed('HOLIDAYS','DELETE',l_audit_id);
  END IF;
END;
/
