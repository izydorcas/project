
SPOOL ../screenshots/index_plan_before.txt
EXPLAIN PLAN SET STATEMENT_ID='CUTWISE_OBS_BEFORE' FOR
SELECT /*+ INDEX(o idx_obs_team_date) */ o.observation_id, o.actual_productivity
FROM productivity_observation o
WHERE o.team_id=1 AND o.production_date>=DATE '2015-01-01' ORDER BY o.production_date;
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(NULL,'CUTWISE_OBS_BEFORE','BASIC +PREDICATE'));
SPOOL OFF
