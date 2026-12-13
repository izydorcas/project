-- Name: Dorcas Izabayo | Student ID: 28870 | Group: B (Tuesday)
-- Project: CutWise Project | Phase VII live demonstration
-- Run as DORCAS_ADMIN in the project PDB after Phases IV, V, and VI.
-- Creates a P7 DEMO product and batch, calls a real procedure and function,
-- displays the returned database rows, then rolls back the fixture records.
SET SERVEROUTPUT ON
SET FEEDBACK ON
SET VERIFY OFF
SET PAGESIZE 50
SET LINESIZE 140
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK
SPOOL innovation/results/phase7_live_demo_results.txt

SAVEPOINT phase7_live_demo;
VARIABLE p7_batch_id NUMBER
VARIABLE p7_remaining NUMBER

BEGIN
  pkg_phase6_policy.p_set_test_date(TRUNC(SYSDATE, 'IW') + 5);
END;
/

DECLARE
  l_stamp VARCHAR2(16) := TO_CHAR(SYSTIMESTAMP, 'YYMMDDHH24MISSFF2');
  l_product_id product.product_id%TYPE;
BEGIN
  INSERT INTO product (product_id, product_code, product_name, product_kind, scrap_limit_pct)
  VALUES (seq_product.NEXTVAL, 'P7D' || l_stamp, 'P7 DEMO - ROLLBACK ONLY', 'APPAREL', 10)
  RETURNING product_id INTO l_product_id;

  pr_create_batch(
    p_batch_code         => 'P7DEMO-' || l_stamp,
    p_product_id         => l_product_id,
    p_default_pattern_id => NULL,
    p_planned_units      => 25,
    p_started_on         => TRUNC(SYSDATE),
    p_batch_id_out       => :p7_batch_id
  );
  :p7_remaining := fn_batch_remaining_units(:p7_batch_id);
  DBMS_OUTPUT.PUT_LINE('PASS: pr_create_batch returned batch id ' || :p7_batch_id);
  DBMS_OUTPUT.PUT_LINE('PASS: fn_batch_remaining_units returned ' || :p7_remaining);
END;
/

SELECT batch_id, batch_code, product_id, planned_units, completed_units, batch_status
  FROM production_batch
 WHERE batch_id = :p7_batch_id;

SELECT :p7_remaining AS function_remaining_units FROM dual;

BEGIN
  pkg_phase6_policy.p_clear_test_date;
END;
/
ROLLBACK TO phase7_live_demo;
PROMPT P7 DEMO fixture rows were rolled back. Phase VI autonomous audit rows remain.
SPOOL OFF
