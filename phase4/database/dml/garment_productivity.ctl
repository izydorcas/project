-- Name: Dorcas Izabayo | Student ID: 28870 | Group: B (Tuesday)
-- Project: CutWise Project | Phase IV
OPTIONS (SKIP=1)
LOAD DATA
CHARACTERSET AL32UTF8
INFILE '/tmp/cutwise/phase4/garments_worker_productivity.csv'
APPEND
INTO TABLE STG_GARMENT_PRODUCTIVITY
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' TRAILING NULLCOLS
(
  date_text CHAR(40), quarter_text CHAR(40), department_text CHAR(80),
  day_text CHAR(40), team_text CHAR(40), targeted_productivity_text CHAR(40),
  smv_text CHAR(40), wip_text CHAR(40), overtime_text CHAR(40),
  incentive_text CHAR(40), idle_time_text CHAR(40), idle_men_text CHAR(40),
  style_change_text CHAR(40), workers_text CHAR(40), actual_productivity_text CHAR(40)
)
