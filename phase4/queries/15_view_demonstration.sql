
SET PAGESIZE 30
SET LINESIZE 130
SPOOL ../screenshots/view_results.txt
PROMPT === Joined detail view: first five real observations ===
SELECT production_date,department_name,team_no,actual_productivity
FROM vw_productivity_detail ORDER BY production_date,department_name,team_no FETCH FIRST 5 ROWS ONLY;
PROMPT === Grouped reporting view ===
SELECT * FROM vw_productivity_by_department ORDER BY department_name;
PROMPT === Read-only operational view (empty until workshop data is collected) ===
SELECT COUNT(*) open_batch_rows FROM vw_open_cutwise_batches;
PROMPT === Cut/yield view (empty until workshop data is collected) ===
SELECT COUNT(*) batch_yield_rows FROM vw_cutwise_batch_yield;
SPOOL OFF
