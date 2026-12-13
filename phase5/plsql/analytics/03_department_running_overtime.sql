-- Name: Dorcas Izabayo | Student ID: 28870 | Group: B (Tuesday)
-- Project: CutWise Project | Phase V
-- Business question: How much overtime has each department accumulated across recorded dates?
WITH daily_department AS (
  SELECT dep.department_id, dep.department_name, d.production_date,
         ROUND(SUM(o.over_time), 2) daily_overtime
    FROM productivity_observation o
    JOIN production_day d ON d.production_date = o.production_date
    JOIN production_team t ON t.team_id = o.team_id
    JOIN department dep ON dep.department_id = t.department_id
   GROUP BY dep.department_id, dep.department_name, d.production_date
)
SELECT department_name, production_date, daily_overtime,
       ROUND(SUM(daily_overtime) OVER (
         PARTITION BY department_id
         ORDER BY production_date
         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ), 2) running_overtime
  FROM daily_department
 ORDER BY department_name, production_date;
