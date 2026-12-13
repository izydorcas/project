-- Name: Dorcas Izabayo | Student ID: 28870 | Group: B (Tuesday)
-- Project: CutWise Project | Phase VI
-- Run once as a security administrator. Assign roles to existing accounts separately.
WHENEVER SQLERROR EXIT SQL.SQLCODE

CREATE ROLE cutwise_employee_role;
CREATE ROLE cutwise_readonly_role;
CREATE ROLE cutwise_holiday_admin_role;
CREATE ROLE cutwise_auditor_role;

-- Employees can read project data and perform workshop DML. Triggers enforce dates.
GRANT SELECT ON department TO cutwise_employee_role;
GRANT SELECT ON production_team TO cutwise_employee_role;
GRANT SELECT ON production_day TO cutwise_employee_role;
GRANT SELECT ON productivity_observation TO cutwise_employee_role;
GRANT SELECT ON material_type TO cutwise_employee_role;
GRANT SELECT ON material_roll TO cutwise_employee_role;
GRANT SELECT ON product TO cutwise_employee_role;
GRANT SELECT ON pattern TO cutwise_employee_role;
GRANT SELECT ON production_batch TO cutwise_employee_role;
GRANT SELECT ON cutting_run TO cutwise_employee_role;
GRANT SELECT ON offcut TO cutwise_employee_role;
GRANT SELECT ON assembly_event TO cutwise_employee_role;
GRANT SELECT ON wastage_alert TO cutwise_employee_role;
GRANT SELECT ON holidays TO cutwise_employee_role;
GRANT INSERT, UPDATE, DELETE ON material_type TO cutwise_employee_role;
GRANT INSERT, UPDATE, DELETE ON material_roll TO cutwise_employee_role;
GRANT INSERT, UPDATE, DELETE ON product TO cutwise_employee_role;
GRANT INSERT, UPDATE, DELETE ON pattern TO cutwise_employee_role;
GRANT INSERT, UPDATE, DELETE ON production_batch TO cutwise_employee_role;
GRANT INSERT, UPDATE, DELETE ON cutting_run TO cutwise_employee_role;
GRANT INSERT, UPDATE, DELETE ON offcut TO cutwise_employee_role;
GRANT INSERT, UPDATE, DELETE ON assembly_event TO cutwise_employee_role;
GRANT INSERT, UPDATE, DELETE ON wastage_alert TO cutwise_employee_role;
GRANT SELECT ON vw_open_cutwise_batches TO cutwise_employee_role;
GRANT SELECT ON vw_cutwise_batch_yield TO cutwise_employee_role;

-- Read-only users have no base-table DML grants.
GRANT SELECT ON department TO cutwise_readonly_role;
GRANT SELECT ON production_team TO cutwise_readonly_role;
GRANT SELECT ON production_day TO cutwise_readonly_role;
GRANT SELECT ON productivity_observation TO cutwise_readonly_role;
GRANT SELECT ON material_type TO cutwise_readonly_role;
GRANT SELECT ON material_roll TO cutwise_readonly_role;
GRANT SELECT ON product TO cutwise_readonly_role;
GRANT SELECT ON pattern TO cutwise_readonly_role;
GRANT SELECT ON production_batch TO cutwise_readonly_role;
GRANT SELECT ON cutting_run TO cutwise_readonly_role;
GRANT SELECT ON offcut TO cutwise_readonly_role;
GRANT SELECT ON assembly_event TO cutwise_readonly_role;
GRANT SELECT ON wastage_alert TO cutwise_readonly_role;
GRANT SELECT ON vw_productivity_detail TO cutwise_readonly_role;
GRANT SELECT ON vw_productivity_by_department TO cutwise_readonly_role;
GRANT SELECT ON vw_open_cutwise_batches TO cutwise_readonly_role;
GRANT SELECT ON vw_cutwise_batch_yield TO cutwise_readonly_role;

-- Holiday administrators maintain the calendar. Audit rows are read-only.
GRANT SELECT, INSERT, UPDATE, DELETE ON holidays TO cutwise_holiday_admin_role;
GRANT SELECT ON phase6_audit_log TO cutwise_holiday_admin_role;
GRANT SELECT ON phase6_audit_log TO cutwise_auditor_role;
GRANT SELECT ON vw_productivity_detail TO cutwise_auditor_role;
GRANT SELECT ON vw_productivity_by_department TO cutwise_auditor_role;
GRANT SELECT ON vw_open_cutwise_batches TO cutwise_auditor_role;
GRANT SELECT ON vw_cutwise_batch_yield TO cutwise_auditor_role;

-- Test-date controls are deliberately not granted to employee/read-only roles.
-- Example, run separately after creating a named account:
-- GRANT cutwise_employee_role TO existing_employee_user;
-- GRANT cutwise_readonly_role TO existing_readonly_user;
-- GRANT cutwise_holiday_admin_role TO existing_calendar_admin;
-- GRANT cutwise_auditor_role TO existing_auditor;
