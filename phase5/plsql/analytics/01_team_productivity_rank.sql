-- Name: Dorcas Izabayo | Student ID: 28870 | Group: B (Tuesday)
-- Project: CutWise Project | Phase V
-- Business question: Which teams have the highest average measured productivity within each department?
WITH team_scores AS (
  SELECT dep.department_name,
         t.team_id,
         t.team_no,
         COUNT(*) observation_count,
         ROUND(AVG(o.actual_productivity), 4) avg_actual_productivity
    FROM productivity_observation o
    JOIN production_team t ON t.team_id = o.team_id
    JOIN department dep ON dep.department_id = t.department_id
   GROUP BY dep.department_name, t.team_id, t.team_no
)
SELECT department_name, team_no, observation_count, avg_actual_productivity,
       RANK() OVER (
         PARTITION BY department_name
         ORDER BY avg_actual_productivity DESC
       ) department_rank
  FROM team_scores
 ORDER BY department_name, department_rank, team_no;
