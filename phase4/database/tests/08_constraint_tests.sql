
SET SERVEROUTPUT ON
SET FEEDBACK ON
SET PAGESIZE 1000
SET LINESIZE 160
SET TRIMSPOOL ON
COLUMN constraint_name FORMAT A34
COLUMN constraint_type FORMAT A4
COLUMN table_name FORMAT A24
COLUMN status FORMAT A9
COLUMN validated FORMAT A13
SPOOL ../../screenshots/constraint_test_results.txt
WHENEVER SQLERROR CONTINUE
DECLARE
  PROCEDURE rejected(p_label VARCHAR2,p_sql VARCHAR2) IS
  BEGIN
    EXECUTE IMMEDIATE p_sql;
    DBMS_OUTPUT.PUT_LINE('ERROR: was unexpectedly accepted: '||p_label);
  EXCEPTION WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE(p_label||' rejected: '||SQLCODE||' '||SQLERRM);
  END;
BEGIN
  INSERT INTO product(product_code,product_name,product_kind) VALUES('P4-C-UNIQ','Constraint test product','BAG');
  rejected('NOT NULL',q'[INSERT INTO product(product_code,product_name,product_kind) VALUES ('T-NN',NULL,'BAG')]');
  rejected('CHECK',q'[INSERT INTO product(product_code,product_name,product_kind,scrap_limit_pct) VALUES ('T-CK','Test','BAG',101)]');
  rejected('UNIQUE',q'[INSERT INTO product(product_code,product_name,product_kind) VALUES ('P4-C-UNIQ','Duplicate','BAG')]');
  rejected('FOREIGN KEY',q'[INSERT INTO material_roll(roll_code,material_type_id,received_on,received_qty,available_qty,unit_cost) VALUES ('T-FK',-999,DATE '2026-01-01',1,1,1)]');
  rejected('PRIMARY KEY',q'[INSERT INTO department(department_id,department_name) SELECT department_id,'Duplicate id' FROM department WHERE ROWNUM=1]');
END;
/
PROMPT Default demonstration: a new batch with omitted status uses PLANNED; see query below.
SELECT column_name, data_default FROM user_tab_columns
WHERE table_name='PRODUCTION_BATCH' AND column_name='BATCH_STATUS';
PROMPT Constraint catalog; every listed constraint should be ENABLED and VALIDATED.
SET TERMOUT OFF
SELECT constraint_name, constraint_type, table_name, status, validated
FROM user_constraints WHERE constraint_type <> 'O' ORDER BY table_name,constraint_name;
SET TERMOUT ON
SELECT status, validated, COUNT(*) constraint_count FROM user_constraints
WHERE constraint_type <> 'O' GROUP BY status, validated ORDER BY status, validated;
ROLLBACK;
SPOOL OFF
