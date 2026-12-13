-- Name: Dorcas Izabayo | Student ID: 28870 | Group: B (Tuesday)
-- Project: CutWise Project | Phase V
CREATE OR REPLACE PROCEDURE pr_log_assembly_event (
  p_event_ref       IN  assembly_event.event_ref%TYPE,
  p_batch_id        IN  assembly_event.batch_id%TYPE,
  p_stage_code      IN  assembly_event.stage_code%TYPE,
  p_units_in        IN  assembly_event.units_in%TYPE,
  p_units_out       IN  assembly_event.units_out%TYPE,
  p_notes           IN  assembly_event.notes%TYPE,
  p_event_id_out    OUT assembly_event.assembly_event_id%TYPE
)
AUTHID DEFINER
IS
  l_planned_units production_batch.planned_units%TYPE;
  l_batch_status production_batch.batch_status%TYPE;
BEGIN
  SAVEPOINT sp_log_assembly_event;

  IF p_event_ref IS NULL OR TRIM(p_event_ref) IS NULL THEN
    RAISE_APPLICATION_ERROR(-20221, 'Assembly event reference is required.');
  END IF;
  IF p_stage_code IS NULL OR p_stage_code NOT IN ('PREP', 'SEWING', 'FINISHING', 'QC', 'PACKED') THEN
    RAISE_APPLICATION_ERROR(-20222, 'Stage must be PREP, SEWING, FINISHING, QC, or PACKED.');
  END IF;
  IF p_units_in IS NULL OR p_units_in < 0 THEN
    RAISE_APPLICATION_ERROR(-20223, 'Units entering a stage must be zero or greater.');
  END IF;
  IF p_units_out IS NOT NULL AND (p_units_out < 0 OR p_units_out > p_units_in) THEN
    RAISE_APPLICATION_ERROR(-20224, 'Units out must be between zero and units in.');
  END IF;
  IF p_stage_code = 'PACKED' AND p_units_out IS NULL THEN
    RAISE_APPLICATION_ERROR(-20225, 'A PACKED event requires the accepted units-out count.');
  END IF;

  SELECT planned_units, batch_status
    INTO l_planned_units, l_batch_status
    FROM production_batch
   WHERE batch_id = p_batch_id
     FOR UPDATE;

  IF l_batch_status = 'CANCELLED' THEN
    RAISE_APPLICATION_ERROR(-20226, 'Assembly events cannot be added to a cancelled batch.');
  END IF;
  IF p_stage_code = 'PACKED' AND p_units_out > l_planned_units THEN
    RAISE_APPLICATION_ERROR(-20227, 'Packed units cannot exceed the batch plan.');
  END IF;

  p_event_id_out := seq_assembly_event.NEXTVAL;
  INSERT INTO assembly_event (
    assembly_event_id, event_ref, batch_id, stage_code, event_at,
    units_in, units_out, notes
  ) VALUES (
    p_event_id_out, TRIM(p_event_ref), p_batch_id, p_stage_code,
    SYSTIMESTAMP, p_units_in, p_units_out, p_notes
  );

  IF p_stage_code = 'PACKED' THEN
    UPDATE production_batch
       SET completed_units = p_units_out,
           batch_status = CASE WHEN p_units_out = planned_units THEN 'COMPLETE' ELSE 'ASSEMBLY' END
     WHERE batch_id = p_batch_id;
  ELSIF p_stage_code IN ('SEWING', 'FINISHING', 'QC') THEN
    UPDATE production_batch
       SET batch_status = 'ASSEMBLY'
     WHERE batch_id = p_batch_id
       AND batch_status IN ('PLANNED', 'CUTTING', 'ASSEMBLY');
  END IF;
EXCEPTION
  WHEN DUP_VAL_ON_INDEX THEN
    ROLLBACK TO sp_log_assembly_event;
    RAISE_APPLICATION_ERROR(-20231, 'That assembly event reference already exists.');
  WHEN NO_DATA_FOUND THEN
    ROLLBACK TO sp_log_assembly_event;
    RAISE_APPLICATION_ERROR(-20232, 'Production batch was not found.');
  WHEN OTHERS THEN
    ROLLBACK TO sp_log_assembly_event;
    IF SQLCODE BETWEEN -20999 AND -20000 THEN
      RAISE;
    END IF;
    RAISE_APPLICATION_ERROR(-20239, 'Assembly event was not recorded; its changes were rolled back: ' || SQLERRM);
END pr_log_assembly_event;
/
