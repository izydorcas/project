
SET ECHO ON
WHENEVER SQLERROR EXIT SQL.SQLCODE
SPOOL ../../screenshots/load_results.txt

DELETE FROM productivity_observation;
DELETE FROM production_day;
DELETE FROM production_team;
DELETE FROM department;
INSERT INTO department(department_name)
SELECT DISTINCT CASE LOWER(TRIM(department_text)) WHEN 'sweing' THEN 'sewing' ELSE LOWER(TRIM(department_text)) END
FROM stg_garment_productivity;
INSERT INTO production_team(department_id,team_no)
SELECT DISTINCT d.department_id,TO_NUMBER(TRIM(s.team_text))
FROM stg_garment_productivity s
JOIN department d ON d.department_name=CASE LOWER(TRIM(s.department_text)) WHEN 'sweing' THEN 'sewing' ELSE LOWER(TRIM(s.department_text)) END;
INSERT INTO production_day(production_date,quarter_name,weekday_name)
SELECT DISTINCT TO_DATE(TRIM(date_text),'MM/DD/YYYY'),TRIM(quarter_text),TRIM(day_text)
FROM stg_garment_productivity;
INSERT INTO productivity_observation(
  production_date,team_id,targeted_productivity,smv,wip,over_time,incentive,
  idle_time,idle_men,no_of_style_change,no_of_workers,actual_productivity)
SELECT TO_DATE(TRIM(s.date_text),'MM/DD/YYYY'),t.team_id,
       TO_NUMBER(TRIM(s.targeted_productivity_text)),TO_NUMBER(TRIM(s.smv_text)),
       TO_NUMBER(NULLIF(TRIM(s.wip_text),'')),TO_NUMBER(TRIM(s.overtime_text)),
       TO_NUMBER(TRIM(s.incentive_text)),TO_NUMBER(TRIM(s.idle_time_text)),
       TO_NUMBER(TRIM(s.idle_men_text)),TO_NUMBER(TRIM(s.style_change_text)),
       TO_NUMBER(TRIM(s.workers_text)),TO_NUMBER(TRIM(BOTH CHR(13) FROM TRIM(s.actual_productivity_text)))
FROM stg_garment_productivity s
JOIN department d ON d.department_name=CASE LOWER(TRIM(s.department_text)) WHEN 'sweing' THEN 'sewing' ELSE LOWER(TRIM(s.department_text)) END
JOIN production_team t ON t.department_id=d.department_id AND t.team_no=TO_NUMBER(TRIM(s.team_text));
COMMIT;
PROMPT Loaded normalized benchmark rows:
SELECT (SELECT COUNT(*) FROM stg_garment_productivity) staging_rows,
       (SELECT COUNT(*) FROM productivity_observation) observation_rows FROM dual;
SPOOL OFF
