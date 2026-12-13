

SET ECHO ON
SET VERIFY OFF
SET FEEDBACK ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

DEFINE pdb_name        = b_28870_dorcas_cutwise_db
DEFINE admin_user      = dorcas_admin
DEFINE project_prefix  = cutwise

ALTER SESSION SET CONTAINER = &&pdb_name;
SHOW CON_NAME

CREATE TABLESPACE &&project_prefix._data
  DATAFILE SIZE 100M
  AUTOEXTEND ON NEXT 10M MAXSIZE 1G;

CREATE TABLESPACE &&project_prefix._idx
  DATAFILE SIZE 50M
  AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

CREATE TEMPORARY TABLESPACE &&project_prefix._temp
  TEMPFILE SIZE 50M
  AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

ALTER USER &&admin_user
  DEFAULT TABLESPACE   &&project_prefix._data
  TEMPORARY TABLESPACE &&project_prefix._temp;

ALTER USER &&admin_user QUOTA UNLIMITED ON &&project_prefix._data;
ALTER USER &&admin_user QUOTA UNLIMITED ON &&project_prefix._idx;

SELECT username, default_tablespace, temporary_tablespace
FROM   dba_users
WHERE  username = UPPER('&&admin_user');

SELECT tablespace_name, contents, status
FROM   dba_tablespaces
WHERE  tablespace_name IN (
         UPPER('&&project_prefix._data'),
         UPPER('&&project_prefix._idx'),
         UPPER('&&project_prefix._temp')
       )
ORDER  BY tablespace_name;

PROMPT Script 03 complete — tablespaces created and user defaults configured.
