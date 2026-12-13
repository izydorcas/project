
SET ECHO ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

CREATE TABLE stg_garment_productivity (
  date_text VARCHAR2(40), quarter_text VARCHAR2(40), department_text VARCHAR2(80),
  day_text VARCHAR2(40), team_text VARCHAR2(40), targeted_productivity_text VARCHAR2(40),
  smv_text VARCHAR2(40), wip_text VARCHAR2(40), overtime_text VARCHAR2(40),
  incentive_text VARCHAR2(40), idle_time_text VARCHAR2(40), idle_men_text VARCHAR2(40),
  style_change_text VARCHAR2(40), workers_text VARCHAR2(40), actual_productivity_text VARCHAR2(40)
) TABLESPACE cutwise_data;

CREATE SEQUENCE seq_department START WITH 1 NOCACHE;
CREATE TABLE department (
  department_id NUMBER DEFAULT seq_department.NEXTVAL,
  department_name VARCHAR2(30)
) TABLESPACE cutwise_data;
CREATE SEQUENCE seq_production_team START WITH 1 NOCACHE;
CREATE TABLE production_team (
  team_id NUMBER DEFAULT seq_production_team.NEXTVAL,
  department_id NUMBER,
  team_no NUMBER(4)
) TABLESPACE cutwise_data;
CREATE TABLE production_day (
  production_date DATE,
  quarter_name VARCHAR2(12),
  weekday_name VARCHAR2(9)
) TABLESPACE cutwise_data;
CREATE SEQUENCE seq_productivity_observation START WITH 1 NOCACHE;
CREATE TABLE productivity_observation (
  observation_id NUMBER DEFAULT seq_productivity_observation.NEXTVAL,
  production_date DATE,
  team_id NUMBER,
  targeted_productivity NUMBER(8,6),
  smv NUMBER(10,2),
  wip NUMBER(12,2),
  over_time NUMBER(12,2),
  incentive NUMBER(12,2),
  idle_time NUMBER(12,2),
  idle_men NUMBER(8,2),
  no_of_style_change NUMBER(8),
  no_of_workers NUMBER(8,2),
  actual_productivity NUMBER(10,8)
) TABLESPACE cutwise_data;

CREATE SEQUENCE seq_material_type START WITH 1 NOCACHE;
CREATE TABLE material_type (
  material_type_id NUMBER DEFAULT seq_material_type.NEXTVAL,
  material_type_code VARCHAR2(30),
  material_name VARCHAR2(80),
  material_kind VARCHAR2(12),
  base_unit VARCHAR2(12)
) TABLESPACE cutwise_data;
CREATE SEQUENCE seq_material_roll START WITH 1 NOCACHE;
CREATE TABLE material_roll (
  roll_id NUMBER DEFAULT seq_material_roll.NEXTVAL,
  roll_code VARCHAR2(40),
  material_type_id NUMBER,
  received_on DATE,
  received_qty NUMBER(12,3),
  available_qty NUMBER(12,3),
  unit_cost NUMBER(12,2),
  roll_status VARCHAR2(10) DEFAULT 'OPEN'
) TABLESPACE cutwise_data;
CREATE SEQUENCE seq_product START WITH 1 NOCACHE;
CREATE TABLE product (
  product_id NUMBER DEFAULT seq_product.NEXTVAL,
  product_code VARCHAR2(30),
  product_name VARCHAR2(100),
  product_kind VARCHAR2(12),
  scrap_limit_pct NUMBER(5,2) DEFAULT 10
) TABLESPACE cutwise_data;
CREATE SEQUENCE seq_pattern START WITH 1 NOCACHE;
CREATE TABLE pattern (
  pattern_id NUMBER DEFAULT seq_pattern.NEXTVAL,
  pattern_code VARCHAR2(30),
  version_no NUMBER(4),
  product_id NUMBER,
  effective_from DATE,
  effective_to DATE
) TABLESPACE cutwise_data;
CREATE SEQUENCE seq_production_batch START WITH 1 NOCACHE;
CREATE TABLE production_batch (
  batch_id NUMBER DEFAULT seq_production_batch.NEXTVAL,
  batch_code VARCHAR2(40),
  product_id NUMBER,
  default_pattern_id NUMBER,
  planned_units NUMBER(10),
  completed_units NUMBER(10) DEFAULT 0,
  unit_cost NUMBER(12,2),
  started_on DATE,
  batch_status VARCHAR2(12) DEFAULT 'PLANNED'
) TABLESPACE cutwise_data;
CREATE SEQUENCE seq_cutting_run START WITH 1 NOCACHE;
CREATE TABLE cutting_run (
  cutting_run_id NUMBER DEFAULT seq_cutting_run.NEXTVAL,
  cutting_run_ref VARCHAR2(40),
  batch_id NUMBER,
  roll_id NUMBER,
  pattern_id NUMBER,
  cut_at TIMESTAMP DEFAULT SYSTIMESTAMP,
  material_issued_qty NUMBER(12,3),
  product_yield_qty NUMBER(12,3),
  recovered_offcut_qty NUMBER(12,3),
  scrap_qty NUMBER(12,3),
  cut_units NUMBER(10)
) TABLESPACE cutwise_data;
CREATE SEQUENCE seq_offcut START WITH 1 NOCACHE;
CREATE TABLE offcut (
  offcut_id NUMBER DEFAULT seq_offcut.NEXTVAL,
  offcut_code VARCHAR2(40),
  cutting_run_id NUMBER,
  recovered_qty NUMBER(12,3),
  reserved_qty NUMBER(12,3) DEFAULT 0,
  recovered_at TIMESTAMP DEFAULT SYSTIMESTAMP,
  offcut_status VARCHAR2(12) DEFAULT 'AVAILABLE'
) TABLESPACE cutwise_data;
CREATE SEQUENCE seq_assembly_event START WITH 1 NOCACHE;
CREATE TABLE assembly_event (
  assembly_event_id NUMBER DEFAULT seq_assembly_event.NEXTVAL,
  event_ref VARCHAR2(40),
  batch_id NUMBER,
  stage_code VARCHAR2(12),
  event_at TIMESTAMP DEFAULT SYSTIMESTAMP,
  units_in NUMBER(10),
  units_out NUMBER(10),
  notes VARCHAR2(500)
) TABLESPACE cutwise_data;
CREATE SEQUENCE seq_wastage_alert START WITH 1 NOCACHE;
CREATE TABLE wastage_alert (
  wastage_alert_id NUMBER DEFAULT seq_wastage_alert.NEXTVAL,
  alert_ref VARCHAR2(40),
  cutting_run_id NUMBER,
  batch_id NUMBER,
  scrap_pct NUMBER(5,2),
  threshold_pct NUMBER(5,2),
  created_at TIMESTAMP DEFAULT SYSTIMESTAMP,
  alert_status VARCHAR2(10) DEFAULT 'OPEN'
) TABLESPACE cutwise_data;
