-- ============================================================
-- Name      : Dorcas Izabayo
-- Student ID: 28870
-- Group     : B
-- Project   : CutWise Project
-- Script    : 02_create_user.sql
-- Purpose   : Grant DBA role to the PDB admin user and verify
-- Run as    : SYSDBA connected to CDB$ROOT (switches to PDB)
-- ============================================================

SET ECHO ON
SET VERIFY OFF
SET FEEDBACK ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

DEFINE pdb_name   = b_28870_dorcas_cutwise_db
DEFINE admin_user = dorcas_admin

-- Switch into the PDB
ALTER SESSION SET CONTAINER = &&pdb_name;
SHOW CON_NAME

-- Grant the DBA role (admin user was created in 01_create_pdb.sql)
GRANT DBA TO &&admin_user;

-- Verify user status
SELECT username, account_status, common
FROM   dba_users
WHERE  username = UPPER('&&admin_user');

SELECT grantee, granted_role, default_role
FROM   dba_role_privs
WHERE  grantee = UPPER('&&admin_user')
ORDER  BY granted_role;

PROMPT Script 02 complete — DBA role granted. Connect as &&admin_user to &&pdb_name and take a screenshot.
