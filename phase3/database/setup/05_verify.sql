

SET ECHO ON
SET VERIFY OFF
SET FEEDBACK ON
SET PAGESIZE 80
SET LINESIZE 150
SET TRIMSPOOL ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

DEFINE pdb_name       = b_28870_dorcas_cutwise_db
DEFINE admin_user     = dorcas_admin
DEFINE project_prefix = cutwise

DEFINE https_port     = 5570

COLUMN name                 FORMAT A32
COLUMN open_mode            FORMAT A12
COLUMN restricted           FORMAT A10
COLUMN saved_state          FORMAT A12
COLUMN username             FORMAT A16
COLUMN account_status       FORMAT A16
COLUMN default_tablespace   FORMAT A20
COLUMN temporary_tablespace FORMAT A20
COLUMN tablespace_name      FORMAT A20
COLUMN contents             FORMAT A12
COLUMN status               FORMAT A10
COLUMN autoextend           FORMAT A10
COLUMN log_mode             FORMAT A14
COLUMN database_role        FORMAT A14

SPOOL ../../screenshots/phase3_verification.txt

SELECT SYSTIMESTAMP AS evidence_timestamp FROM dual;

PROMPT === 1. PDB status ===
SELECT p.name, p.open_mode, p.restricted, s.state AS saved_state
FROM   v$pdbs p
LEFT   JOIN dba_pdb_saved_states s ON s.con_name = p.name
WHERE  p.name = UPPER('&&pdb_name');

ALTER SESSION SET CONTAINER = &&pdb_name;
SHOW CON_NAME

PROMPT === 2. Admin user tablespace defaults ===
SELECT username, account_status, default_tablespace, temporary_tablespace
FROM   dba_users
WHERE  username = UPPER('&&admin_user');

PROMPT === 3. Data and index tablespace file details ===
SELECT f.tablespace_name,
       ROUND(f.bytes       / 1048576, 2) AS size_mb,
       f.autoextensible                  AS autoextend,
       ROUND(f.increment_by * t.block_size / 1048576, 2) AS next_mb,
       ROUND(f.maxbytes    / 1048576, 2) AS max_mb
FROM   dba_data_files  f
JOIN   dba_tablespaces t ON t.tablespace_name = f.tablespace_name
WHERE  f.tablespace_name IN (
         UPPER('&&project_prefix._data'),
         UPPER('&&project_prefix._idx')
       )
ORDER  BY f.tablespace_name;

PROMPT === 4. Temporary tablespace file details ===
SELECT f.tablespace_name,
       ROUND(f.bytes       / 1048576, 2) AS size_mb,
       f.autoextensible                  AS autoextend,
       ROUND(f.increment_by * t.block_size / 1048576, 2) AS next_mb,
       ROUND(f.maxbytes    / 1048576, 2) AS max_mb
FROM   dba_temp_files  f
JOIN   dba_tablespaces t ON t.tablespace_name = f.tablespace_name
WHERE  f.tablespace_name = UPPER('&&project_prefix._temp');

PROMPT === 5. User quotas ===
SELECT username, tablespace_name,
       DECODE(max_bytes, -1, 'UNLIMITED', TO_CHAR(max_bytes)) AS max_bytes
FROM   dba_ts_quotas
WHERE  username = UPPER('&&admin_user')
  AND  tablespace_name IN (
         UPPER('&&project_prefix._data'),
         UPPER('&&project_prefix._idx')
       )
ORDER  BY tablespace_name;


PROMPT === 6. Requested HTTPS port (EM Express is desupported in 26ai) ===
BEGIN
  DBMS_XDB_CONFIG.SETHTTPSPORT(&&https_port);
END;
/
SELECT DBMS_XDB_CONFIG.GETHTTPSPORT() AS configured_https_port
FROM   dual;

ALTER SESSION SET CONTAINER = CDB$ROOT;

-- 7. CDB archive log mode
PROMPT === 7. CDB archive log mode ===
SELECT name, log_mode, database_role FROM v$database;

SPOOL OFF
PROMPT Script 05 complete — output saved to screenshots/phase3_verification.txt
PROMPT Oracle AI Database 26ai desupports EM Express; use SQL Developer DBA panel for the visual management screenshot.
