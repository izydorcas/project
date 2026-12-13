-- Name: Dorcas Izabayo | Student ID: 28870 | Group: B (Tuesday)
-- Project: CutWise Project | Phase VI
-- Statement-level guards cover all business tables except MATERIAL_ROLL,
-- which uses the compound trigger in 04_material_roll_compound.sql.
WHENEVER SQLERROR EXIT SQL.SQLCODE

CREATE OR REPLACE TRIGGER trg_p6_guard_department
BEFORE INSERT OR UPDATE OR DELETE ON department
DECLARE
  l_audit_id phase6_audit_log.audit_id%TYPE;
BEGIN
  IF INSERTING THEN
    pkg_phase6_audit.p_check_policy('DEPARTMENT','INSERT');
    pkg_phase6_audit.p_log_allowed('DEPARTMENT','INSERT',l_audit_id);
  ELSIF UPDATING THEN
    pkg_phase6_audit.p_check_policy('DEPARTMENT','UPDATE');
    pkg_phase6_audit.p_log_allowed('DEPARTMENT','UPDATE',l_audit_id);
  ELSE
    pkg_phase6_audit.p_check_policy('DEPARTMENT','DELETE');
    pkg_phase6_audit.p_log_allowed('DEPARTMENT','DELETE',l_audit_id);
  END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_p6_guard_production_team
BEFORE INSERT OR UPDATE OR DELETE ON production_team
DECLARE
  l_audit_id phase6_audit_log.audit_id%TYPE;
BEGIN
  IF INSERTING THEN
    pkg_phase6_audit.p_check_policy('PRODUCTION_TEAM','INSERT');
    pkg_phase6_audit.p_log_allowed('PRODUCTION_TEAM','INSERT',l_audit_id);
  ELSIF UPDATING THEN
    pkg_phase6_audit.p_check_policy('PRODUCTION_TEAM','UPDATE');
    pkg_phase6_audit.p_log_allowed('PRODUCTION_TEAM','UPDATE',l_audit_id);
  ELSE
    pkg_phase6_audit.p_check_policy('PRODUCTION_TEAM','DELETE');
    pkg_phase6_audit.p_log_allowed('PRODUCTION_TEAM','DELETE',l_audit_id);
  END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_p6_guard_production_day
BEFORE INSERT OR UPDATE OR DELETE ON production_day
DECLARE
  l_audit_id phase6_audit_log.audit_id%TYPE;
BEGIN
  IF INSERTING THEN
    pkg_phase6_audit.p_check_policy('PRODUCTION_DAY','INSERT');
    pkg_phase6_audit.p_log_allowed('PRODUCTION_DAY','INSERT',l_audit_id);
  ELSIF UPDATING THEN
    pkg_phase6_audit.p_check_policy('PRODUCTION_DAY','UPDATE');
    pkg_phase6_audit.p_log_allowed('PRODUCTION_DAY','UPDATE',l_audit_id);
  ELSE
    pkg_phase6_audit.p_check_policy('PRODUCTION_DAY','DELETE');
    pkg_phase6_audit.p_log_allowed('PRODUCTION_DAY','DELETE',l_audit_id);
  END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_p6_guard_productivity_observation
BEFORE INSERT OR UPDATE OR DELETE ON productivity_observation
DECLARE
  l_audit_id phase6_audit_log.audit_id%TYPE;
BEGIN
  IF INSERTING THEN
    pkg_phase6_audit.p_check_policy('PRODUCTIVITY_OBSERVATION','INSERT');
    pkg_phase6_audit.p_log_allowed('PRODUCTIVITY_OBSERVATION','INSERT',l_audit_id);
  ELSIF UPDATING THEN
    pkg_phase6_audit.p_check_policy('PRODUCTIVITY_OBSERVATION','UPDATE');
    pkg_phase6_audit.p_log_allowed('PRODUCTIVITY_OBSERVATION','UPDATE',l_audit_id);
  ELSE
    pkg_phase6_audit.p_check_policy('PRODUCTIVITY_OBSERVATION','DELETE');
    pkg_phase6_audit.p_log_allowed('PRODUCTIVITY_OBSERVATION','DELETE',l_audit_id);
  END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_p6_guard_material_type
BEFORE INSERT OR UPDATE OR DELETE ON material_type
DECLARE
  l_audit_id phase6_audit_log.audit_id%TYPE;
BEGIN
  IF INSERTING THEN
    pkg_phase6_audit.p_check_policy('MATERIAL_TYPE','INSERT');
    pkg_phase6_audit.p_log_allowed('MATERIAL_TYPE','INSERT',l_audit_id);
  ELSIF UPDATING THEN
    pkg_phase6_audit.p_check_policy('MATERIAL_TYPE','UPDATE');
    pkg_phase6_audit.p_log_allowed('MATERIAL_TYPE','UPDATE',l_audit_id);
  ELSE
    pkg_phase6_audit.p_check_policy('MATERIAL_TYPE','DELETE');
    pkg_phase6_audit.p_log_allowed('MATERIAL_TYPE','DELETE',l_audit_id);
  END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_p6_guard_product
BEFORE INSERT OR UPDATE OR DELETE ON product
DECLARE
  l_audit_id phase6_audit_log.audit_id%TYPE;
BEGIN
  IF INSERTING THEN
    pkg_phase6_audit.p_check_policy('PRODUCT','INSERT');
    pkg_phase6_audit.p_log_allowed('PRODUCT','INSERT',l_audit_id);
  ELSIF UPDATING THEN
    pkg_phase6_audit.p_check_policy('PRODUCT','UPDATE');
    pkg_phase6_audit.p_log_allowed('PRODUCT','UPDATE',l_audit_id);
  ELSE
    pkg_phase6_audit.p_check_policy('PRODUCT','DELETE');
    pkg_phase6_audit.p_log_allowed('PRODUCT','DELETE',l_audit_id);
  END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_p6_guard_pattern
BEFORE INSERT OR UPDATE OR DELETE ON pattern
DECLARE
  l_audit_id phase6_audit_log.audit_id%TYPE;
BEGIN
  IF INSERTING THEN
    pkg_phase6_audit.p_check_policy('PATTERN','INSERT');
    pkg_phase6_audit.p_log_allowed('PATTERN','INSERT',l_audit_id);
  ELSIF UPDATING THEN
    pkg_phase6_audit.p_check_policy('PATTERN','UPDATE');
    pkg_phase6_audit.p_log_allowed('PATTERN','UPDATE',l_audit_id);
  ELSE
    pkg_phase6_audit.p_check_policy('PATTERN','DELETE');
    pkg_phase6_audit.p_log_allowed('PATTERN','DELETE',l_audit_id);
  END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_p6_guard_production_batch
BEFORE INSERT OR UPDATE OR DELETE ON production_batch
DECLARE
  l_audit_id phase6_audit_log.audit_id%TYPE;
BEGIN
  IF INSERTING THEN
    pkg_phase6_audit.p_check_policy('PRODUCTION_BATCH','INSERT');
    pkg_phase6_audit.p_log_allowed('PRODUCTION_BATCH','INSERT',l_audit_id);
  ELSIF UPDATING THEN
    pkg_phase6_audit.p_check_policy('PRODUCTION_BATCH','UPDATE');
    pkg_phase6_audit.p_log_allowed('PRODUCTION_BATCH','UPDATE',l_audit_id);
  ELSE
    pkg_phase6_audit.p_check_policy('PRODUCTION_BATCH','DELETE');
    pkg_phase6_audit.p_log_allowed('PRODUCTION_BATCH','DELETE',l_audit_id);
  END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_p6_guard_cutting_run
BEFORE INSERT OR UPDATE OR DELETE ON cutting_run
DECLARE
  l_audit_id phase6_audit_log.audit_id%TYPE;
BEGIN
  IF INSERTING THEN
    pkg_phase6_audit.p_check_policy('CUTTING_RUN','INSERT');
    pkg_phase6_audit.p_log_allowed('CUTTING_RUN','INSERT',l_audit_id);
  ELSIF UPDATING THEN
    pkg_phase6_audit.p_check_policy('CUTTING_RUN','UPDATE');
    pkg_phase6_audit.p_log_allowed('CUTTING_RUN','UPDATE',l_audit_id);
  ELSE
    pkg_phase6_audit.p_check_policy('CUTTING_RUN','DELETE');
    pkg_phase6_audit.p_log_allowed('CUTTING_RUN','DELETE',l_audit_id);
  END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_p6_guard_offcut
BEFORE INSERT OR UPDATE OR DELETE ON offcut
DECLARE
  l_audit_id phase6_audit_log.audit_id%TYPE;
BEGIN
  IF INSERTING THEN
    pkg_phase6_audit.p_check_policy('OFFCUT','INSERT');
    pkg_phase6_audit.p_log_allowed('OFFCUT','INSERT',l_audit_id);
  ELSIF UPDATING THEN
    pkg_phase6_audit.p_check_policy('OFFCUT','UPDATE');
    pkg_phase6_audit.p_log_allowed('OFFCUT','UPDATE',l_audit_id);
  ELSE
    pkg_phase6_audit.p_check_policy('OFFCUT','DELETE');
    pkg_phase6_audit.p_log_allowed('OFFCUT','DELETE',l_audit_id);
  END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_p6_guard_assembly_event
BEFORE INSERT OR UPDATE OR DELETE ON assembly_event
DECLARE
  l_audit_id phase6_audit_log.audit_id%TYPE;
BEGIN
  IF INSERTING THEN
    pkg_phase6_audit.p_check_policy('ASSEMBLY_EVENT','INSERT');
    pkg_phase6_audit.p_log_allowed('ASSEMBLY_EVENT','INSERT',l_audit_id);
  ELSIF UPDATING THEN
    pkg_phase6_audit.p_check_policy('ASSEMBLY_EVENT','UPDATE');
    pkg_phase6_audit.p_log_allowed('ASSEMBLY_EVENT','UPDATE',l_audit_id);
  ELSE
    pkg_phase6_audit.p_check_policy('ASSEMBLY_EVENT','DELETE');
    pkg_phase6_audit.p_log_allowed('ASSEMBLY_EVENT','DELETE',l_audit_id);
  END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_p6_guard_wastage_alert
BEFORE INSERT OR UPDATE OR DELETE ON wastage_alert
DECLARE
  l_audit_id phase6_audit_log.audit_id%TYPE;
BEGIN
  IF INSERTING THEN
    pkg_phase6_audit.p_check_policy('WASTAGE_ALERT','INSERT');
    pkg_phase6_audit.p_log_allowed('WASTAGE_ALERT','INSERT',l_audit_id);
  ELSIF UPDATING THEN
    pkg_phase6_audit.p_check_policy('WASTAGE_ALERT','UPDATE');
    pkg_phase6_audit.p_log_allowed('WASTAGE_ALERT','UPDATE',l_audit_id);
  ELSE
    pkg_phase6_audit.p_check_policy('WASTAGE_ALERT','DELETE');
    pkg_phase6_audit.p_log_allowed('WASTAGE_ALERT','DELETE',l_audit_id);
  END IF;
END;
/
