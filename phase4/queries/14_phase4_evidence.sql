
SET PAGESIZE 50
SET LINESIZE 130
COLUMN pdb_name FORMAT A34
COLUMN evidence_time FORMAT A32
PROMPT === Connected PDB and evidence time ===
SELECT SYS_CONTEXT('USERENV','CON_NAME') pdb_name,
       TO_CHAR(SYSTIMESTAMP,'YYYY-MM-DD HH24:MI:SS TZH:TZM') evidence_time FROM dual;
PROMPT === Loaded benchmark record counts ===
SELECT (SELECT COUNT(*) FROM stg_garment_productivity) staging_rows,
       (SELECT COUNT(*) FROM productivity_observation) normalized_rows,
       (SELECT COUNT(*) FROM production_team) teams,
       (SELECT COUNT(*) FROM production_day) production_days FROM dual;
PROMPT === Department normalization results ===
SELECT department_name,COUNT(*) team_count FROM department d
JOIN production_team t ON t.department_id=d.department_id
GROUP BY department_name ORDER BY department_name;
PROMPT === Missing WIP and orphan observations ===
SELECT COUNT(*) missing_wip FROM productivity_observation WHERE wip IS NULL;
SELECT COUNT(*) orphan_observations FROM productivity_observation o
LEFT JOIN production_day d ON d.production_date=o.production_date
LEFT JOIN production_team t ON t.team_id=o.team_id
WHERE d.production_date IS NULL OR t.team_id IS NULL;
PROMPT === Named table constraints ===
SELECT status,validated,COUNT(*) constraint_count FROM user_constraints
WHERE constraint_type <> 'O' GROUP BY status,validated ORDER BY status,validated;
