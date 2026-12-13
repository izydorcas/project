
SET ECHO ON
SET PAGESIZE 50
SET LINESIZE 140
WHENEVER SQLERROR EXIT SQL.SQLCODE
SPOOL ../../screenshots/cleaning_results.txt
PROMPT === Raw row count ===
SELECT COUNT(*) staged_rows FROM stg_garment_productivity;
PROMPT === Department spelling and whitespace variants before normalization ===
SELECT department_text, COUNT(*) row_count FROM stg_garment_productivity
GROUP BY department_text ORDER BY department_text;
PROMPT === Rows changed by department trimming and spelling normalization ===
SELECT COUNT(*) trailing_space_rows FROM stg_garment_productivity
WHERE LENGTH(department_text)>LENGTH(TRIM(department_text));
SELECT COUNT(*) spelling_rows FROM stg_garment_productivity
WHERE LOWER(TRIM(department_text))='sweing';
PROMPT === Blank WIP values retained as NULL ===
SELECT COUNT(*) blank_wip_rows FROM stg_garment_productivity WHERE TRIM(wip_text) IS NULL;
PROMPT === Conversion and rejection counts ===
SELECT COUNT(*) parsed_date_rows FROM stg_garment_productivity
WHERE VALIDATE_CONVERSION(TRIM(date_text) AS DATE, 'MM/DD/YYYY')=1;
SELECT SUM(CASE WHEN TRIM(targeted_productivity_text) IS NOT NULL THEN 1 ELSE 0 END
         + CASE WHEN TRIM(smv_text) IS NOT NULL THEN 1 ELSE 0 END
         + CASE WHEN TRIM(wip_text) IS NOT NULL THEN 1 ELSE 0 END
         + CASE WHEN TRIM(overtime_text) IS NOT NULL THEN 1 ELSE 0 END
         + CASE WHEN TRIM(incentive_text) IS NOT NULL THEN 1 ELSE 0 END
         + CASE WHEN TRIM(idle_time_text) IS NOT NULL THEN 1 ELSE 0 END
         + CASE WHEN TRIM(idle_men_text) IS NOT NULL THEN 1 ELSE 0 END
         + CASE WHEN TRIM(style_change_text) IS NOT NULL THEN 1 ELSE 0 END
         + CASE WHEN TRIM(workers_text) IS NOT NULL THEN 1 ELSE 0 END
         + CASE WHEN TRIM(BOTH CHR(13) FROM TRIM(actual_productivity_text)) IS NOT NULL THEN 1 ELSE 0 END) numeric_values_converted
FROM stg_garment_productivity;
SELECT COUNT(*) invalid_numeric_rows FROM stg_garment_productivity
WHERE NOT REGEXP_LIKE(TRIM(targeted_productivity_text),'^[+-]?[0-9]+([.][0-9]+)?$')
   OR NOT REGEXP_LIKE(TRIM(smv_text),'^[+-]?[0-9]+([.][0-9]+)?$')
   OR (TRIM(wip_text) IS NOT NULL AND NOT REGEXP_LIKE(TRIM(wip_text),'^[+-]?[0-9]+([.][0-9]+)?$'))
   OR NOT REGEXP_LIKE(TRIM(overtime_text),'^[+-]?[0-9]+([.][0-9]+)?$')
   OR NOT REGEXP_LIKE(TRIM(incentive_text),'^[+-]?[0-9]+([.][0-9]+)?$')
   OR NOT REGEXP_LIKE(TRIM(idle_time_text),'^[+-]?[0-9]+([.][0-9]+)?$')
   OR NOT REGEXP_LIKE(TRIM(idle_men_text),'^[+-]?[0-9]+([.][0-9]+)?$')
   OR NOT REGEXP_LIKE(TRIM(style_change_text),'^[+-]?[0-9]+([.][0-9]+)?$')
   OR NOT REGEXP_LIKE(TRIM(workers_text),'^[+-]?[0-9]+([.][0-9]+)?$')
   OR NOT REGEXP_LIKE(TRIM(BOTH CHR(13) FROM TRIM(actual_productivity_text)),'^[+-]?[0-9]+([.][0-9]+)?$');
SELECT COUNT(*) invalid_dates FROM stg_garment_productivity
WHERE VALIDATE_CONVERSION(TRIM(date_text) AS DATE, 'MM/DD/YYYY')=0;
PROMPT === Duplicate normalized observations (expected zero) ===
SELECT COUNT(*) duplicate_keys FROM (
  SELECT TO_DATE(TRIM(date_text),'MM/DD/YYYY'),
         CASE LOWER(TRIM(department_text)) WHEN 'sweing' THEN 'sewing' ELSE LOWER(TRIM(department_text)) END,
         TO_NUMBER(TRIM(team_text))
  FROM stg_garment_productivity
  GROUP BY TO_DATE(TRIM(date_text),'MM/DD/YYYY'),
           CASE LOWER(TRIM(department_text)) WHEN 'sweing' THEN 'sewing' ELSE LOWER(TRIM(department_text)) END,
           TO_NUMBER(TRIM(team_text)) HAVING COUNT(*)>1
);
PROMPT Cleaning applied at load: date and numeric text converted; spaces trimmed;
PROMPT 'sweing' mapped to 'sewing'; blank WIP kept NULL; productivity values > 1 retained.
SPOOL OFF
