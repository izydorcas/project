-- Name: Dorcas Izabayo | Student ID: 28870 | Group: B (Tuesday)
-- Project: CutWise Project | Phase V
-- Business question: Is a team's productivity trend changing across its last seven recorded observations?
WITH daily_team AS (
  SELECT t.team_id, dep.department_name, t.team_no, d.production_date,
         ROUND(AVG(o.actual_productivity), 4) avg_actual_productivity
    FROM productivity_observation o
    JOIN production_day d ON d.production_date = o.production_date
    JOIN production_team t ON t.team_id = o.team_id
    JOIN department dep ON dep.department_id = t.department_id
   GROUP BY t.team_id, dep.department_name, t.team_no, d.production_date
)
SELECT department_name, team_no, production_date, avg_actual_productivity,
       ROUND(AVG(avg_actual_productivity) OVER (
         PARTITION BY team_id
         ORDER BY production_date
         ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
       ), 4) moving_avg_last_seven_observations
  FROM daily_team
 ORDER BY team_id, production_date;
