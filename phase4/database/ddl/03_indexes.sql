
SET ECHO ON
WHENEVER SQLERROR EXIT SQL.SQLCODE
CREATE INDEX idx_roll_material_type ON material_roll(material_type_id) TABLESPACE cutwise_idx;
CREATE INDEX idx_pattern_product_id ON pattern(product_id) TABLESPACE cutwise_idx;
CREATE INDEX idx_batch_product_id ON production_batch(product_id) TABLESPACE cutwise_idx;
CREATE INDEX idx_batch_pattern_id ON production_batch(default_pattern_id) TABLESPACE cutwise_idx;
CREATE INDEX idx_cut_roll_id ON cutting_run(roll_id) TABLESPACE cutwise_idx;
CREATE INDEX idx_cut_pattern_id ON cutting_run(pattern_id) TABLESPACE cutwise_idx;
CREATE INDEX idx_offcut_cut_id ON offcut(cutting_run_id) TABLESPACE cutwise_idx;
CREATE INDEX idx_event_batch_id ON assembly_event(batch_id) TABLESPACE cutwise_idx;
CREATE INDEX idx_alert_batch_id ON wastage_alert(batch_id) TABLESPACE cutwise_idx;
CREATE INDEX idx_obs_team_date ON productivity_observation(team_id, production_date) TABLESPACE cutwise_idx;
CREATE INDEX idx_cut_batch_date ON cutting_run(batch_id, cut_at) TABLESPACE cutwise_idx;
CREATE INDEX idx_alert_upper_ref ON wastage_alert(UPPER(alert_ref)) TABLESPACE cutwise_idx;

