
SET ECHO ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

ALTER TABLE department MODIFY (department_name CONSTRAINT nn_department_department_name NOT NULL);
ALTER TABLE production_team MODIFY (department_id CONSTRAINT nn_production_team_department_id NOT NULL);
ALTER TABLE production_team MODIFY (team_no CONSTRAINT nn_production_team_team_no NOT NULL);
ALTER TABLE production_day MODIFY (quarter_name CONSTRAINT nn_production_day_quarter_name NOT NULL);
ALTER TABLE production_day MODIFY (weekday_name CONSTRAINT nn_production_day_weekday_name NOT NULL);
ALTER TABLE productivity_observation MODIFY (production_date CONSTRAINT nn_productivity_observation_production_date NOT NULL);
ALTER TABLE productivity_observation MODIFY (team_id CONSTRAINT nn_productivity_observation_team_id NOT NULL);
ALTER TABLE productivity_observation MODIFY (targeted_productivity CONSTRAINT nn_productivity_observation_targeted_productivity NOT NULL);
ALTER TABLE productivity_observation MODIFY (smv CONSTRAINT nn_productivity_observation_smv NOT NULL);
ALTER TABLE productivity_observation MODIFY (over_time CONSTRAINT nn_productivity_observation_over_time NOT NULL);
ALTER TABLE productivity_observation MODIFY (incentive CONSTRAINT nn_productivity_observation_incentive NOT NULL);
ALTER TABLE productivity_observation MODIFY (idle_time CONSTRAINT nn_productivity_observation_idle_time NOT NULL);
ALTER TABLE productivity_observation MODIFY (idle_men CONSTRAINT nn_productivity_observation_idle_men NOT NULL);
ALTER TABLE productivity_observation MODIFY (no_of_style_change CONSTRAINT nn_productivity_observation_no_of_style_change NOT NULL);
ALTER TABLE productivity_observation MODIFY (no_of_workers CONSTRAINT nn_productivity_observation_no_of_workers NOT NULL);
ALTER TABLE productivity_observation MODIFY (actual_productivity CONSTRAINT nn_productivity_observation_actual_productivity NOT NULL);
ALTER TABLE material_type MODIFY (material_type_code CONSTRAINT nn_material_type_material_type_code NOT NULL);
ALTER TABLE material_type MODIFY (material_name CONSTRAINT nn_material_type_material_name NOT NULL);
ALTER TABLE material_type MODIFY (material_kind CONSTRAINT nn_material_type_material_kind NOT NULL);
ALTER TABLE material_type MODIFY (base_unit CONSTRAINT nn_material_type_base_unit NOT NULL);
ALTER TABLE material_roll MODIFY (roll_code CONSTRAINT nn_material_roll_roll_code NOT NULL);
ALTER TABLE material_roll MODIFY (material_type_id CONSTRAINT nn_material_roll_material_type_id NOT NULL);
ALTER TABLE material_roll MODIFY (received_on CONSTRAINT nn_material_roll_received_on NOT NULL);
ALTER TABLE material_roll MODIFY (received_qty CONSTRAINT nn_material_roll_received_qty NOT NULL);
ALTER TABLE material_roll MODIFY (available_qty CONSTRAINT nn_material_roll_available_qty NOT NULL);
ALTER TABLE material_roll MODIFY (unit_cost CONSTRAINT nn_material_roll_unit_cost NOT NULL);
ALTER TABLE material_roll MODIFY (roll_status CONSTRAINT nn_material_roll_roll_status NOT NULL);
ALTER TABLE product MODIFY (product_code CONSTRAINT nn_product_product_code NOT NULL);
ALTER TABLE product MODIFY (product_name CONSTRAINT nn_product_product_name NOT NULL);
ALTER TABLE product MODIFY (product_kind CONSTRAINT nn_product_product_kind NOT NULL);
ALTER TABLE product MODIFY (scrap_limit_pct CONSTRAINT nn_product_scrap_limit_pct NOT NULL);
ALTER TABLE pattern MODIFY (pattern_code CONSTRAINT nn_pattern_pattern_code NOT NULL);
ALTER TABLE pattern MODIFY (version_no CONSTRAINT nn_pattern_version_no NOT NULL);
ALTER TABLE pattern MODIFY (product_id CONSTRAINT nn_pattern_product_id NOT NULL);
ALTER TABLE pattern MODIFY (effective_from CONSTRAINT nn_pattern_effective_from NOT NULL);
ALTER TABLE production_batch MODIFY (batch_code CONSTRAINT nn_production_batch_batch_code NOT NULL);
ALTER TABLE production_batch MODIFY (product_id CONSTRAINT nn_production_batch_product_id NOT NULL);
ALTER TABLE production_batch MODIFY (planned_units CONSTRAINT nn_production_batch_planned_units NOT NULL);
ALTER TABLE production_batch MODIFY (completed_units CONSTRAINT nn_production_batch_completed_units NOT NULL);
ALTER TABLE production_batch MODIFY (started_on CONSTRAINT nn_production_batch_started_on NOT NULL);
ALTER TABLE production_batch MODIFY (batch_status CONSTRAINT nn_production_batch_batch_status NOT NULL);
ALTER TABLE cutting_run MODIFY (cutting_run_ref CONSTRAINT nn_cutting_run_cutting_run_ref NOT NULL);
ALTER TABLE cutting_run MODIFY (batch_id CONSTRAINT nn_cutting_run_batch_id NOT NULL);
ALTER TABLE cutting_run MODIFY (roll_id CONSTRAINT nn_cutting_run_roll_id NOT NULL);
ALTER TABLE cutting_run MODIFY (pattern_id CONSTRAINT nn_cutting_run_pattern_id NOT NULL);
ALTER TABLE cutting_run MODIFY (cut_at CONSTRAINT nn_cutting_run_cut_at NOT NULL);
ALTER TABLE cutting_run MODIFY (material_issued_qty CONSTRAINT nn_cutting_run_material_issued_qty NOT NULL);
ALTER TABLE cutting_run MODIFY (product_yield_qty CONSTRAINT nn_cutting_run_product_yield_qty NOT NULL);
ALTER TABLE cutting_run MODIFY (recovered_offcut_qty CONSTRAINT nn_cutting_run_recovered_offcut_qty NOT NULL);
ALTER TABLE cutting_run MODIFY (scrap_qty CONSTRAINT nn_cutting_run_scrap_qty NOT NULL);
ALTER TABLE cutting_run MODIFY (cut_units CONSTRAINT nn_cutting_run_cut_units NOT NULL);
ALTER TABLE offcut MODIFY (offcut_code CONSTRAINT nn_offcut_offcut_code NOT NULL);
ALTER TABLE offcut MODIFY (cutting_run_id CONSTRAINT nn_offcut_cutting_run_id NOT NULL);
ALTER TABLE offcut MODIFY (recovered_qty CONSTRAINT nn_offcut_recovered_qty NOT NULL);
ALTER TABLE offcut MODIFY (reserved_qty CONSTRAINT nn_offcut_reserved_qty NOT NULL);
ALTER TABLE offcut MODIFY (recovered_at CONSTRAINT nn_offcut_recovered_at NOT NULL);
ALTER TABLE offcut MODIFY (offcut_status CONSTRAINT nn_offcut_offcut_status NOT NULL);
ALTER TABLE assembly_event MODIFY (event_ref CONSTRAINT nn_assembly_event_event_ref NOT NULL);
ALTER TABLE assembly_event MODIFY (batch_id CONSTRAINT nn_assembly_event_batch_id NOT NULL);
ALTER TABLE assembly_event MODIFY (stage_code CONSTRAINT nn_assembly_event_stage_code NOT NULL);
ALTER TABLE assembly_event MODIFY (event_at CONSTRAINT nn_assembly_event_event_at NOT NULL);
ALTER TABLE assembly_event MODIFY (units_in CONSTRAINT nn_assembly_event_units_in NOT NULL);
ALTER TABLE wastage_alert MODIFY (alert_ref CONSTRAINT nn_wastage_alert_alert_ref NOT NULL);
ALTER TABLE wastage_alert MODIFY (cutting_run_id CONSTRAINT nn_wastage_alert_cutting_run_id NOT NULL);
ALTER TABLE wastage_alert MODIFY (batch_id CONSTRAINT nn_wastage_alert_batch_id NOT NULL);
ALTER TABLE wastage_alert MODIFY (scrap_pct CONSTRAINT nn_wastage_alert_scrap_pct NOT NULL);
ALTER TABLE wastage_alert MODIFY (threshold_pct CONSTRAINT nn_wastage_alert_threshold_pct NOT NULL);
ALTER TABLE wastage_alert MODIFY (created_at CONSTRAINT nn_wastage_alert_created_at NOT NULL);
ALTER TABLE wastage_alert MODIFY (alert_status CONSTRAINT nn_wastage_alert_alert_status NOT NULL);

ALTER TABLE department ADD CONSTRAINT pk_department PRIMARY KEY (department_id) USING INDEX TABLESPACE cutwise_idx;
ALTER TABLE department ADD CONSTRAINT uq_department_name UNIQUE (department_name) USING INDEX TABLESPACE cutwise_idx;
ALTER TABLE production_team ADD CONSTRAINT pk_production_team PRIMARY KEY (team_id) USING INDEX TABLESPACE cutwise_idx;
ALTER TABLE production_team ADD CONSTRAINT uq_team_dept_no UNIQUE (department_id, team_no) USING INDEX TABLESPACE cutwise_idx;
ALTER TABLE production_team ADD CONSTRAINT fk_team_department FOREIGN KEY (department_id) REFERENCES department(department_id);
ALTER TABLE production_day ADD CONSTRAINT pk_production_day PRIMARY KEY (production_date) USING INDEX TABLESPACE cutwise_idx;
ALTER TABLE production_day ADD CONSTRAINT ck_day_quarter CHECK (quarter_name IN ('Quarter1','Quarter2','Quarter3','Quarter4','Quarter5'));
ALTER TABLE production_day ADD CONSTRAINT ck_day_weekday CHECK (weekday_name IN ('Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday'));
ALTER TABLE productivity_observation ADD CONSTRAINT pk_productivity_obs PRIMARY KEY (observation_id) USING INDEX TABLESPACE cutwise_idx;
ALTER TABLE productivity_observation ADD CONSTRAINT uq_obs_day_team UNIQUE (production_date, team_id) USING INDEX TABLESPACE cutwise_idx;
ALTER TABLE productivity_observation ADD CONSTRAINT fk_obs_day FOREIGN KEY (production_date) REFERENCES production_day(production_date) ON DELETE CASCADE;
ALTER TABLE productivity_observation ADD CONSTRAINT fk_obs_team FOREIGN KEY (team_id) REFERENCES production_team(team_id);
ALTER TABLE productivity_observation ADD CONSTRAINT ck_obs_target CHECK (targeted_productivity BETWEEN 0 AND 1);
ALTER TABLE productivity_observation ADD CONSTRAINT ck_obs_nonnegative CHECK (smv >= 0 AND wip >= 0 AND over_time >= 0 AND incentive >= 0 AND idle_time >= 0 AND idle_men >= 0 AND no_of_style_change >= 0 AND no_of_workers >= 0 AND actual_productivity >= 0);

ALTER TABLE material_type ADD CONSTRAINT pk_material_type PRIMARY KEY (material_type_id) USING INDEX TABLESPACE cutwise_idx;
ALTER TABLE material_type ADD CONSTRAINT uq_material_type_code UNIQUE (material_type_code) USING INDEX TABLESPACE cutwise_idx;
ALTER TABLE material_type ADD CONSTRAINT uq_material_name UNIQUE (material_name) USING INDEX TABLESPACE cutwise_idx;
ALTER TABLE material_type ADD CONSTRAINT ck_material_kind CHECK (material_kind IN ('FABRIC','LEATHER','OTHER'));
ALTER TABLE material_roll ADD CONSTRAINT pk_material_roll PRIMARY KEY (roll_id) USING INDEX TABLESPACE cutwise_idx;
ALTER TABLE material_roll ADD CONSTRAINT uq_roll_code UNIQUE (roll_code) USING INDEX TABLESPACE cutwise_idx;
ALTER TABLE material_roll ADD CONSTRAINT fk_roll_type FOREIGN KEY (material_type_id) REFERENCES material_type(material_type_id);
ALTER TABLE material_roll ADD CONSTRAINT ck_roll_qty CHECK (received_qty > 0 AND available_qty BETWEEN 0 AND received_qty AND unit_cost >= 0);
ALTER TABLE material_roll ADD CONSTRAINT ck_roll_status CHECK (roll_status IN ('OPEN','EMPTY','HOLD'));
ALTER TABLE product ADD CONSTRAINT pk_product PRIMARY KEY (product_id) USING INDEX TABLESPACE cutwise_idx;
ALTER TABLE product ADD CONSTRAINT uq_product_code UNIQUE (product_code) USING INDEX TABLESPACE cutwise_idx;
ALTER TABLE product ADD CONSTRAINT ck_product_kind CHECK (product_kind IN ('APPAREL','BAG','OTHER'));
ALTER TABLE product ADD CONSTRAINT ck_product_scrap CHECK (scrap_limit_pct BETWEEN 0 AND 100);
ALTER TABLE pattern ADD CONSTRAINT pk_pattern PRIMARY KEY (pattern_id) USING INDEX TABLESPACE cutwise_idx;
ALTER TABLE pattern ADD CONSTRAINT uq_pattern_version UNIQUE (pattern_code, version_no) USING INDEX TABLESPACE cutwise_idx;
ALTER TABLE pattern ADD CONSTRAINT fk_pattern_product FOREIGN KEY (product_id) REFERENCES product(product_id);
ALTER TABLE pattern ADD CONSTRAINT ck_pattern_dates CHECK (effective_to IS NULL OR effective_to >= effective_from);
ALTER TABLE production_batch ADD CONSTRAINT pk_production_batch PRIMARY KEY (batch_id) USING INDEX TABLESPACE cutwise_idx;
ALTER TABLE production_batch ADD CONSTRAINT uq_batch_code UNIQUE (batch_code) USING INDEX TABLESPACE cutwise_idx;
ALTER TABLE production_batch ADD CONSTRAINT fk_batch_product FOREIGN KEY (product_id) REFERENCES product(product_id);
ALTER TABLE production_batch ADD CONSTRAINT fk_batch_pattern FOREIGN KEY (default_pattern_id) REFERENCES pattern(pattern_id) ON DELETE SET NULL;
ALTER TABLE production_batch ADD CONSTRAINT ck_batch_units CHECK (planned_units > 0 AND completed_units BETWEEN 0 AND planned_units);
ALTER TABLE production_batch ADD CONSTRAINT ck_batch_cost CHECK (unit_cost IS NULL OR unit_cost >= 0);
ALTER TABLE production_batch ADD CONSTRAINT ck_batch_status CHECK (batch_status IN ('PLANNED','CUTTING','ASSEMBLY','COMPLETE','CANCELLED'));
ALTER TABLE cutting_run ADD CONSTRAINT pk_cutting_run PRIMARY KEY (cutting_run_id) USING INDEX TABLESPACE cutwise_idx;
ALTER TABLE cutting_run ADD CONSTRAINT uq_cutting_ref UNIQUE (cutting_run_ref) USING INDEX TABLESPACE cutwise_idx;
ALTER TABLE cutting_run ADD CONSTRAINT fk_cut_batch FOREIGN KEY (batch_id) REFERENCES production_batch(batch_id) ON DELETE CASCADE;
ALTER TABLE cutting_run ADD CONSTRAINT fk_cut_roll FOREIGN KEY (roll_id) REFERENCES material_roll(roll_id);
ALTER TABLE cutting_run ADD CONSTRAINT fk_cut_pattern FOREIGN KEY (pattern_id) REFERENCES pattern(pattern_id);
ALTER TABLE cutting_run ADD CONSTRAINT ck_cut_quantities CHECK (material_issued_qty > 0 AND product_yield_qty >= 0 AND recovered_offcut_qty >= 0 AND scrap_qty >= 0 AND cut_units > 0 AND product_yield_qty + recovered_offcut_qty + scrap_qty <= material_issued_qty);
ALTER TABLE offcut ADD CONSTRAINT pk_offcut PRIMARY KEY (offcut_id) USING INDEX TABLESPACE cutwise_idx;
ALTER TABLE offcut ADD CONSTRAINT uq_offcut_code UNIQUE (offcut_code) USING INDEX TABLESPACE cutwise_idx;
ALTER TABLE offcut ADD CONSTRAINT fk_offcut_cut FOREIGN KEY (cutting_run_id) REFERENCES cutting_run(cutting_run_id) ON DELETE CASCADE;
ALTER TABLE offcut ADD CONSTRAINT ck_offcut_qty CHECK (recovered_qty > 0 AND reserved_qty BETWEEN 0 AND recovered_qty);
ALTER TABLE offcut ADD CONSTRAINT ck_offcut_status CHECK (offcut_status IN ('AVAILABLE','RESERVED','USED','DISCARDED'));
ALTER TABLE assembly_event ADD CONSTRAINT pk_assembly_event PRIMARY KEY (assembly_event_id) USING INDEX TABLESPACE cutwise_idx;
ALTER TABLE assembly_event ADD CONSTRAINT uq_event_ref UNIQUE (event_ref) USING INDEX TABLESPACE cutwise_idx;
ALTER TABLE assembly_event ADD CONSTRAINT fk_event_batch FOREIGN KEY (batch_id) REFERENCES production_batch(batch_id) ON DELETE CASCADE;
ALTER TABLE assembly_event ADD CONSTRAINT ck_event_stage CHECK (stage_code IN ('PREP','SEWING','FINISHING','QC','PACKED'));
ALTER TABLE assembly_event ADD CONSTRAINT ck_event_units CHECK (units_in >= 0 AND (units_out IS NULL OR units_out BETWEEN 0 AND units_in));
ALTER TABLE wastage_alert ADD CONSTRAINT pk_wastage_alert PRIMARY KEY (wastage_alert_id) USING INDEX TABLESPACE cutwise_idx;
ALTER TABLE wastage_alert ADD CONSTRAINT uq_alert_ref UNIQUE (alert_ref) USING INDEX TABLESPACE cutwise_idx;
ALTER TABLE wastage_alert ADD CONSTRAINT uq_alert_cut UNIQUE (cutting_run_id) USING INDEX TABLESPACE cutwise_idx;
ALTER TABLE wastage_alert ADD CONSTRAINT fk_alert_cut FOREIGN KEY (cutting_run_id) REFERENCES cutting_run(cutting_run_id) ON DELETE CASCADE;
ALTER TABLE wastage_alert ADD CONSTRAINT fk_alert_batch FOREIGN KEY (batch_id) REFERENCES production_batch(batch_id) ON DELETE CASCADE;
ALTER TABLE wastage_alert ADD CONSTRAINT ck_alert_pct CHECK (scrap_pct BETWEEN 0 AND 100 AND threshold_pct BETWEEN 0 AND 100 AND scrap_pct > threshold_pct);
ALTER TABLE wastage_alert ADD CONSTRAINT ck_alert_status CHECK (alert_status IN ('OPEN','REVIEWED','CLOSED'));

-- The optional default pattern must belong to the same product as its batch.
-- This trigger permits ON DELETE SET NULL while preserving that cross-column rule.
CREATE OR REPLACE TRIGGER trg_batch_pattern_product
BEFORE INSERT OR UPDATE OF product_id, default_pattern_id ON production_batch
FOR EACH ROW
DECLARE
  l_pattern_product_id product.product_id%TYPE;
BEGIN
  IF :NEW.default_pattern_id IS NOT NULL THEN
    SELECT product_id INTO l_pattern_product_id FROM pattern
    WHERE pattern_id=:NEW.default_pattern_id;
    IF l_pattern_product_id <> :NEW.product_id THEN
      RAISE_APPLICATION_ERROR(-20001,'Default pattern must belong to the batch product.');
    END IF;
  END IF;
END;
/

PROMPT Constraint state summary (all should be ENABLED / VALIDATED)
SELECT status, validated, COUNT(*) constraint_count FROM user_constraints
WHERE constraint_type <> 'O' GROUP BY status, validated ORDER BY status, validated;
