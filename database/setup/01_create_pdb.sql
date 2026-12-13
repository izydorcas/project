

SET ECHO ON
SET VERIFY OFF
SET FEEDBACK ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

DEFINE pdb_name        = b_28870_dorcas_cutwise_db
DEFINE admin_user      = dorcas_admin
ACCEPT admin_password CHAR PROMPT 'Enter a strong local password for dorcas_admin: ' HIDE
SET ECHO OFF
DEFINE pdb_file_dest   = /opt/oracle/oradata/

SHOW CON_NAME

SELECT name, value
FROM   v$parameter
WHERE  name IN ('db_create_file_dest', 'pdb_file_name_convert')
ORDER  BY name;

CREATE PLUGGABLE DATABASE &&pdb_name
  ADMIN USER &&admin_user IDENTIFIED BY "&&admin_password"
  CREATE_FILE_DEST = '&&pdb_file_dest';

ALTER PLUGGABLE DATABASE &&pdb_name OPEN READ WRITE;
ALTER PLUGGABLE DATABASE &&pdb_name SAVE STATE;

SELECT name, open_mode, restricted
FROM   v$pdbs
WHERE  name = UPPER('&&pdb_name');

PROMPT Script 01 complete — PDB created, opened, and state saved.
UNDEFINE admin_password
