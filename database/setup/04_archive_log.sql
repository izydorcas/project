

SET ECHO ON
SET FEEDBACK ON
WHENEVER SQLERROR EXIT SQL.SQLCODE


SHOW CON_NAME

SELECT name, log_mode, database_role
FROM   v$database;



PROMPT Script 04 complete — archive log mode checked. See comments for local enablement steps.
