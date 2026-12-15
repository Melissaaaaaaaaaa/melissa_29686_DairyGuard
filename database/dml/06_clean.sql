-- Name: NAHIMANA Melissa | Student ID: 29686 | Group: I | Project: DairyGuard
-- Run as: MELISSA_ADMIN in PDB i_29686_melissa_dairyguard_db
-- Purpose: Clean staging data - trim spaces, cast types, normalize grade text.

SET SERVEROUTPUT ON
SET FEEDBACK ON

PROMPT ============================================================
PROMPT BEFORE CLEANING
PROMPT ============================================================
SELECT 'stg_milk_raw'        AS tbl, COUNT(*) AS row_count FROM stg_milk_raw
UNION ALL
SELECT 'stg_operational_raw',       COUNT(*) FROM stg_operational_raw;

PROMPT ============================================================
PROMPT STEP 1: Trim spaces in stg_milk_raw + lowercase grade
PROMPT ============================================================
UPDATE stg_milk_raw
   SET ph         = TRIM(ph),
       temprature = TRIM(temprature),
       taste      = TRIM(taste),
       odor       = TRIM(odor),
       fat        = TRIM(fat),
       turbidity  = TRIM(turbidity),
       colour     = TRIM(colour),
       grade      = LOWER(TRIM(grade));

PROMPT Rows in stg_milk_raw after trim + lowercase:

SELECT COUNT(*) AS total FROM stg_milk_raw;

PROMPT ============================================================
PROMPT STEP 2: Normalize grade spelling variants
PROMPT ============================================================
SELECT DISTINCT grade FROM stg_milk_raw ORDER BY grade;

UPDATE stg_milk_raw SET grade = 'high'   WHERE UPPER(grade) LIKE 'HI%';
UPDATE stg_milk_raw SET grade = 'medium' WHERE UPPER(grade) LIKE 'MED%';
UPDATE stg_milk_raw SET grade = 'low'    WHERE UPPER(grade) LIKE 'LO%';

PROMPT ============================================================
PROMPT STEP 3: Trim spaces in stg_operational_raw
PROMPT ============================================================
UPDATE stg_operational_raw
   SET quality_row_id    = TRIM(quality_row_id),
       delivery_date     = TRIM(delivery_date),
       delivery_session  = UPPER(TRIM(delivery_session)),
       farmer_code       = UPPER(TRIM(farmer_code)),
       coop_code         = UPPER(TRIM(coop_code)),
       tank_code         = UPPER(TRIM(tank_code)),
       volume_litres     = TRIM(volume_litres);

PROMPT ============================================================
PROMPT STEP 4: Deduplication check
PROMPT ============================================================
SELECT COUNT(*) AS total_rows,
       COUNT(DISTINCT ph||'|'||temprature||'|'||taste||'|'||odor||'|'||fat||'|'||turbidity||'|'||colour||'|'||grade) AS distinct_milk_combos
  FROM stg_milk_raw;

SELECT COUNT(*) AS total_rows,
       COUNT(DISTINCT quality_row_id) AS distinct_ids
  FROM stg_operational_raw;

PROMPT ============================================================
PROMPT AFTER CLEANING
PROMPT ============================================================
SELECT 'stg_milk_raw'        AS tbl, COUNT(*) AS row_count FROM stg_milk_raw
UNION ALL
SELECT 'stg_operational_raw',       COUNT(*) FROM stg_operational_raw;

COMMIT;