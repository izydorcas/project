
SET PAGESIZE 80
SET LINESIZE 160
SET FEEDBACK ON
WHENEVER SQLERROR EXIT SQL.SQLCODE
SPOOL ../../screenshots/validation_results.txt
PROMPT === Source and normalized row counts ===
SELECT 'STG_GARMENT_PRODUCTIVITY' table_name,COUNT(*) row_count FROM stg_garment_productivity
UNION ALL SELECT 'PRODUCTIVITY_OBSERVATION',COUNT(*) FROM productivity_observation
UNION ALL SELECT 'PRODUCTION_TEAM',COUNT(*) FROM production_team
UNION ALL SELECT 'PRODUCTION_DAY',COUNT(*) FROM production_day;
PROMPT === Missing parent checks (expected zero) ===
SELECT COUNT(*) orphan_observations FROM productivity_observation o
LEFT JOIN production_day d ON d.production_date=o.production_date
LEFT JOIN production_team t ON t.team_id=o.team_id
WHERE d.production_date IS NULL OR t.team_id IS NULL;
PROMPT === All constraints enabled and validated ===
SELECT status,validated,COUNT(*) constraint_count FROM user_constraints
WHERE constraint_type <> 'O' GROUP BY status,validated;
PROMPT === Benchmark joins and summary ===
SELECT * FROM vw_productivity_by_department ORDER BY department_name;
PROMPT === View row counts ===
SELECT 'VW_PRODUCTIVITY_DETAIL' view_name,COUNT(*) row_count FROM vw_productivity_detail
UNION ALL SELECT 'VW_PRODUCTIVITY_BY_DEPARTMENT',COUNT(*) FROM vw_productivity_by_department
UNION ALL SELECT 'VW_OPEN_CUTWISE_BATCHES',COUNT(*) FROM vw_open_cutwise_batches
UNION ALL SELECT 'VW_CUTWISE_BATCH_YIELD',COUNT(*) FROM vw_cutwise_batch_yield;
PROMPT === Operational rows require real workshop records and intentionally start empty ===
SELECT (SELECT COUNT(*) FROM material_roll) roll_rows,
       (SELECT COUNT(*) FROM cutting_run) cutting_rows,
       (SELECT COUNT(*) FROM offcut) offcut_rows FROM dual;
SPOOL OFF
