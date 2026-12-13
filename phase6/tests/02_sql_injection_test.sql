-- Name: Dorcas Izabayo | Student ID: 28870 | Group: B (Tuesday)
-- Project: CutWise Project | Phase VI
SET SERVEROUTPUT ON
WHENEVER SQLERROR EXIT SQL.SQLCODE
SPOOL tests/results/phase6_injection_results.txt
SELECT SYS_CONTEXT('USERENV','CON_NAME') pdb_name,
       SYS_CONTEXT('USERENV','SESSION_USER') database_user FROM dual;

DECLARE
  l_untrusted_value VARCHAR2(80) := q'[' OR '1'='1' --]';
  l_match_count PLS_INTEGER;
BEGIN
  -- This is a static, bind-based predicate. The payload is a value, never SQL text.
  SELECT COUNT(*)
    INTO l_match_count
    FROM product
   WHERE product_code = l_untrusted_value;

  IF l_match_count <> 0 THEN
    RAISE_APPLICATION_ERROR(-20721, 'FAIL: injection payload unexpectedly matched a product.');
  END IF;
  DBMS_OUTPUT.PUT_LINE('PASS: SQL injection text was treated as a literal value.');
END;
/
SPOOL OFF
