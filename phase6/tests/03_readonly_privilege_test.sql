-- Name: Dorcas Izabayo | Student ID: 28870 | Group: B (Tuesday)
-- Project: CutWise Project | Phase VI
-- Connect as a test user granted only CUTWISE_READONLY_ROLE.
SET SERVEROUTPUT ON
SET FEEDBACK ON
WHENEVER SQLERROR CONTINUE NONE
SPOOL tests/results/phase6_readonly_privilege_results.txt
SELECT SYS_CONTEXT('USERENV','CON_NAME') pdb_name,
       SYS_CONTEXT('USERENV','SESSION_USER') database_user FROM dual;
SELECT role FROM session_roles ORDER BY role;
PROMPT The following UPDATE must fail because the role has no UPDATE privilege.
UPDATE dorcas_admin.material_roll SET roll_status = roll_status WHERE 1 = 0;
SHOW SQLCODE
SPOOL OFF
