
SET PAGESIZE 50
SET LINESIZE 160
SPOOL ../screenshots/reporting_query_results.txt
PROMPT === Multi-table join ===
SELECT department_name,team_no,COUNT(*) observation_count,
       ROUND(AVG(actual_productivity),4) avg_productivity
FROM vw_productivity_detail GROUP BY department_name,team_no ORDER BY department_name,team_no;
PROMPT === Summary view ===
SELECT * FROM vw_productivity_by_department ORDER BY department_name;
PROMPT === Subquery: teams above overall average actual productivity ===
SELECT department_name,team_no,ROUND(AVG(actual_productivity),4) team_average
FROM vw_productivity_detail GROUP BY department_name,team_no
HAVING AVG(actual_productivity) > (SELECT AVG(actual_productivity) FROM productivity_observation)
ORDER BY department_name,team_no;
PROMPT === Protected view query ===
SELECT * FROM vw_open_cutwise_batches ORDER BY started_on,batch_code;
PROMPT === CutWise yield summary ===
SELECT * FROM vw_cutwise_batch_yield ORDER BY batch_code;
SPOOL OFF
