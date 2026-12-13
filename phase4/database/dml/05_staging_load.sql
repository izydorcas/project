
SET ECHO ON
WHENEVER SQLERROR EXIT SQL.SQLCODE
TRUNCATE TABLE stg_garment_productivity;
PROMPT STG_GARMENT_PRODUCTIVITY is empty and ready for the 1,197-row source CSV.
DESC stg_garment_productivity
