
SET ECHO ON
WHENEVER SQLERROR EXIT SQL.SQLCODE
CREATE OR REPLACE VIEW vw_productivity_detail AS
SELECT o.observation_id, d.production_date, d.quarter_name, d.weekday_name,
       dep.department_name, t.team_no, o.targeted_productivity, o.smv, o.wip,
       o.over_time, o.incentive, o.idle_time, o.idle_men, o.no_of_style_change,
       o.no_of_workers, o.actual_productivity
FROM productivity_observation o
JOIN production_day d ON d.production_date=o.production_date
JOIN production_team t ON t.team_id=o.team_id
JOIN department dep ON dep.department_id=t.department_id;

CREATE OR REPLACE VIEW vw_productivity_by_department AS
SELECT dep.department_name, COUNT(*) observation_count,
       ROUND(AVG(o.actual_productivity),4) avg_actual_productivity,
       ROUND(AVG(o.targeted_productivity),4) avg_targeted_productivity,
       ROUND(SUM(o.over_time),2) total_overtime
FROM productivity_observation o
JOIN production_team t ON t.team_id=o.team_id
JOIN department dep ON dep.department_id=t.department_id
GROUP BY dep.department_name;

CREATE OR REPLACE VIEW vw_open_cutwise_batches AS
SELECT b.batch_code, p.product_code, p.product_name, b.planned_units,
       b.completed_units, b.started_on, b.batch_status, b.unit_cost
FROM production_batch b JOIN product p ON p.product_id=b.product_id
WHERE b.batch_status IN ('PLANNED','CUTTING','ASSEMBLY') WITH READ ONLY;

CREATE OR REPLACE VIEW vw_cutwise_batch_yield AS
SELECT b.batch_code, p.product_code, COUNT(c.cutting_run_id) cut_count,
       NVL(SUM(c.material_issued_qty),0) material_issued,
       NVL(SUM(c.product_yield_qty),0) product_yield,
       NVL(SUM(c.recovered_offcut_qty),0) recovered_offcuts,
       NVL(SUM(c.scrap_qty),0) scrap_qty,
       CASE WHEN SUM(c.material_issued_qty)>0 THEN
         ROUND(100*SUM(c.scrap_qty)/SUM(c.material_issued_qty),2) END scrap_pct
FROM production_batch b JOIN product p ON p.product_id=b.product_id
LEFT JOIN cutting_run c ON c.batch_id=b.batch_id
GROUP BY b.batch_code,p.product_code;
