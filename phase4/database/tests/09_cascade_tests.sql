
SET SERVEROUTPUT ON
SET FEEDBACK ON
WHENEVER SQLERROR EXIT SQL.SQLCODE
SPOOL ../../screenshots/delete_rule_results.txt
SAVEPOINT before_delete_rule_tests;
INSERT INTO product(product_code,product_name,product_kind) VALUES('P4DEL','Delete-rule test','BAG');
INSERT INTO pattern(pattern_code,version_no,product_id,effective_from)
SELECT 'P4PAT',1,product_id,DATE '2026-01-01' FROM product WHERE product_code='P4DEL';
INSERT INTO production_batch(batch_code,product_id,default_pattern_id,planned_units,started_on)
SELECT 'P4BATCH',p.product_id,pa.pattern_id,1,DATE '2026-01-01'
FROM product p CROSS JOIN pattern pa WHERE p.product_code='P4DEL' AND pa.pattern_code='P4PAT';
INSERT INTO assembly_event(event_ref,batch_id,stage_code,units_in)
SELECT 'P4EVENT',batch_id,'PREP',1 FROM production_batch WHERE batch_code='P4BATCH';
DELETE FROM pattern WHERE pattern_code='P4PAT';
PROMPT SET NULL result: default_pattern_id should now be NULL.
SELECT batch_code,default_pattern_id FROM production_batch WHERE batch_code='P4BATCH';
BEGIN
  DELETE FROM product WHERE product_code='P4DEL';
EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('NO ACTION parent delete rejected: '||SQLCODE||' '||SQLERRM);
END;
/
DELETE FROM production_batch WHERE batch_code='P4BATCH';
PROMPT CASCADE result: deleting P4BATCH removed its child assembly event (expected 0 remain).
SELECT COUNT(*) remaining_events FROM assembly_event WHERE event_ref='P4EVENT';
ROLLBACK TO before_delete_rule_tests;
ROLLBACK;
SPOOL OFF
