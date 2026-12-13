
SET PAGESIZE 30
SET LINESIZE 90
COLUMN cleaning_step FORMAT A42
COLUMN row_count FORMAT 999999
SELECT 'Raw rows staged' cleaning_step,COUNT(*) row_count FROM stg_garment_productivity
UNION ALL SELECT 'Rows with department whitespace trimmed',COUNT(*) FROM stg_garment_productivity
 WHERE LENGTH(department_text)>LENGTH(TRIM(department_text))
UNION ALL SELECT 'Rows with spelling sweing mapped to sewing',COUNT(*) FROM stg_garment_productivity
 WHERE LOWER(TRIM(department_text))='sweing'
UNION ALL SELECT 'Blank WIP values kept NULL',COUNT(*) FROM stg_garment_productivity
 WHERE TRIM(wip_text) IS NULL
UNION ALL SELECT 'Numeric source values converted',SUM(CASE WHEN TRIM(targeted_productivity_text) IS NOT NULL THEN 1 ELSE 0 END
 + CASE WHEN TRIM(smv_text) IS NOT NULL THEN 1 ELSE 0 END
 + CASE WHEN TRIM(wip_text) IS NOT NULL THEN 1 ELSE 0 END
 + CASE WHEN TRIM(overtime_text) IS NOT NULL THEN 1 ELSE 0 END
 + CASE WHEN TRIM(incentive_text) IS NOT NULL THEN 1 ELSE 0 END
 + CASE WHEN TRIM(idle_time_text) IS NOT NULL THEN 1 ELSE 0 END
 + CASE WHEN TRIM(idle_men_text) IS NOT NULL THEN 1 ELSE 0 END
 + CASE WHEN TRIM(style_change_text) IS NOT NULL THEN 1 ELSE 0 END
 + CASE WHEN TRIM(workers_text) IS NOT NULL THEN 1 ELSE 0 END
 + CASE WHEN TRIM(BOTH CHR(13) FROM TRIM(actual_productivity_text)) IS NOT NULL THEN 1 ELSE 0 END) FROM stg_garment_productivity
UNION ALL SELECT 'Dates successfully parsed',COUNT(*) FROM stg_garment_productivity
 WHERE VALIDATE_CONVERSION(TRIM(date_text) AS DATE,'MM/DD/YYYY')=1
UNION ALL SELECT 'Invalid dates',COUNT(*) FROM stg_garment_productivity
 WHERE VALIDATE_CONVERSION(TRIM(date_text) AS DATE,'MM/DD/YYYY')=0
UNION ALL SELECT 'Duplicate normalized date/team keys',COUNT(*) FROM (
 SELECT TO_DATE(TRIM(date_text),'MM/DD/YYYY'),
        CASE LOWER(TRIM(department_text)) WHEN 'sweing' THEN 'sewing' ELSE LOWER(TRIM(department_text)) END,
        TO_NUMBER(TRIM(team_text))
 FROM stg_garment_productivity
 GROUP BY TO_DATE(TRIM(date_text),'MM/DD/YYYY'),
          CASE LOWER(TRIM(department_text)) WHEN 'sweing' THEN 'sewing' ELSE LOWER(TRIM(department_text)) END,
          TO_NUMBER(TRIM(team_text)) HAVING COUNT(*)>1
);
