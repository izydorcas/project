-- Name: Dorcas Izabayo | Student ID: 28870 | Group: B (Tuesday)
-- Project: CutWise Project | Phase VI
-- Run once as the schema owner after Phase IV.
WHENEVER SQLERROR EXIT SQL.SQLCODE

CREATE TABLE holidays (
  holiday_date DATE CONSTRAINT pk_holidays PRIMARY KEY,
  holiday_name VARCHAR2(100) CONSTRAINT nn_holidays_name NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP NOT NULL,
  created_by VARCHAR2(128) NOT NULL,
  CONSTRAINT ck_holidays_midnight CHECK (holiday_date = TRUNC(holiday_date))
);

CREATE SEQUENCE seq_phase6_audit_log START WITH 1 NOCACHE;

CREATE TABLE phase6_audit_log (
  audit_id NUMBER CONSTRAINT pk_phase6_audit_log PRIMARY KEY,
  database_user VARCHAR2(128) CONSTRAINT nn_p6_audit_user NOT NULL,
  event_time TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP NOT NULL,
  policy_date DATE CONSTRAINT nn_p6_audit_policy_date NOT NULL,
  table_name VARCHAR2(128) CONSTRAINT nn_p6_audit_table NOT NULL,
  operation VARCHAR2(6) CONSTRAINT nn_p6_audit_operation NOT NULL,
  result VARCHAR2(7) CONSTRAINT nn_p6_audit_result NOT NULL,
  rows_affected NUMBER,
  CONSTRAINT ck_p6_audit_operation CHECK (operation IN ('INSERT','UPDATE','DELETE')),
  CONSTRAINT ck_p6_audit_result CHECK (result IN ('ALLOWED','DENIED')),
  CONSTRAINT ck_p6_audit_rows CHECK (rows_affected IS NULL OR rows_affected >= 0)
);

CREATE INDEX idx_p6_audit_time ON phase6_audit_log(event_time);
CREATE INDEX idx_p6_audit_user_time ON phase6_audit_log(database_user, event_time);
