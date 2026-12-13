-- Name: Dorcas Izabayo | Student ID: 28870 | Group: B (Tuesday)
-- Project: CutWise Project | Phase V
CREATE OR REPLACE PACKAGE pkg_cutwise_workflow AUTHID DEFINER AS
  PROCEDURE pr_record_cut (
    p_cutting_run_ref       IN  cutting_run.cutting_run_ref%TYPE,
    p_batch_id              IN  cutting_run.batch_id%TYPE,
    p_roll_id               IN  cutting_run.roll_id%TYPE,
    p_pattern_id            IN  cutting_run.pattern_id%TYPE,
    p_material_issued_qty   IN  cutting_run.material_issued_qty%TYPE,
    p_product_yield_qty    IN  cutting_run.product_yield_qty%TYPE,
    p_recovered_offcut_qty IN  cutting_run.recovered_offcut_qty%TYPE,
    p_scrap_qty             IN  cutting_run.scrap_qty%TYPE,
    p_cut_units             IN  cutting_run.cut_units%TYPE,
    p_cutting_run_id_out    OUT cutting_run.cutting_run_id%TYPE
  );
END pkg_cutwise_workflow;
/
