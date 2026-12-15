-- Name: NAHIMANA Melissa | Student ID: 29686 | Group: I | Project: DairyGuard
-- Run as: MELISSA_ADMIN in PDB i_29686_melissa_dairyguard_db
-- Purpose: Load parent tables first, then child tables, so every FK finds its parent.

SET FEEDBACK ON

PROMPT ============================================================
PROMPT Clear target tables (children first)
PROMPT ============================================================
DELETE FROM audit_log;
DELETE FROM farmer_payouts;
DELETE FROM quality_tests;
DELETE FROM deliveries;
DELETE FROM cooling_tanks;
DELETE FROM farmers;
DELETE FROM grades;
DELETE FROM cooperatives;
COMMIT;

PROMPT ============================================================
PROMPT 1. GRADES (from DISTINCT grade values)
PROMPT ============================================================
INSERT INTO grades (grade_code, description)
SELECT grade,
       CASE grade
         WHEN 'high'   THEN 'Grade A - accepted'
         WHEN 'medium' THEN 'Grade B - accepted'
         WHEN 'low'    THEN 'Rejected'
         ELSE 'Unknown'
       END
  FROM (SELECT DISTINCT grade FROM stg_milk_raw WHERE grade IS NOT NULL);
COMMIT;

SELECT * FROM grades ORDER BY grade_id;

PROMPT ============================================================
PROMPT 2. COOPERATIVES
PROMPT ============================================================
INSERT INTO cooperatives (coop_code, coop_name, district, sector, manager_role)
SELECT coop_code,
       'Coop ' || coop_code,
       CASE coop_code
         WHEN 'C01' THEN 'Gasabo'
         WHEN 'C02' THEN 'Bugesera'
         WHEN 'C03' THEN 'Nyarugenge'
         WHEN 'C04' THEN 'Kicukiro'
         WHEN 'C05' THEN 'Rwamagana'
         ELSE 'Unknown'
       END,
       'Sector ' || coop_code,
       'MCC Manager'
  FROM (SELECT DISTINCT coop_code FROM stg_operational_raw WHERE coop_code IS NOT NULL)
 ORDER BY coop_code;
COMMIT;

SELECT coop_id, coop_code, coop_name, district FROM cooperatives ORDER BY coop_code;

PROMPT ============================================================
PROMPT 3. FARMERS
PROMPT ============================================================
INSERT INTO farmers (farmer_code, coop_id, active)
SELECT s.farmer_code, c.coop_id, 'Y'
  FROM (SELECT DISTINCT farmer_code, coop_code
          FROM stg_operational_raw
         WHERE farmer_code IS NOT NULL) s
  JOIN cooperatives c ON c.coop_code = s.coop_code;
COMMIT;

SELECT COUNT(*) AS farmer_count FROM farmers;

PROMPT ============================================================
PROMPT 4. COOLING_TANKS
PROMPT ============================================================
INSERT INTO cooling_tanks (tank_code, coop_id, max_capacity_l, target_temp_c)
SELECT s.tank_code, c.coop_id, 2000, 4
  FROM (SELECT DISTINCT tank_code, coop_code
          FROM stg_operational_raw
         WHERE tank_code IS NOT NULL) s
  JOIN cooperatives c ON c.coop_code = s.coop_code;
COMMIT;

SELECT COUNT(*) AS tank_count FROM cooling_tanks;

PROMPT ============================================================
PROMPT 5. DELIVERIES
PROMPT ============================================================
INSERT INTO deliveries (delivery_id, delivery_date, delivery_session, farmer_id, tank_id, volume_litres)
SELECT TO_NUMBER(s.quality_row_id),
       TO_DATE(s.delivery_date, 'YYYY-MM-DD'),
       s.delivery_session,
       f.farmer_id,
       t.tank_id,
       TO_NUMBER(s.volume_litres)
  FROM stg_operational_raw s
  JOIN farmers       f ON f.farmer_code = s.farmer_code
  JOIN cooling_tanks t ON t.tank_code   = s.tank_code;
COMMIT;

SELECT COUNT(*) AS delivery_count FROM deliveries;

PROMPT ============================================================
PROMPT 6. QUALITY_TESTS
PROMPT ============================================================
INSERT INTO quality_tests (test_id, delivery_id, ph, temperature_c,
                           taste_code, odor_code, fat_code, turbidity_code,
                           colour_value, grade_id)
SELECT TO_NUMBER(o.quality_row_id) AS test_id,
       TO_NUMBER(o.quality_row_id) AS delivery_id,
       TO_NUMBER(m.ph),
       TO_NUMBER(m.temprature),
       TO_NUMBER(m.taste),
       TO_NUMBER(m.odor),
       TO_NUMBER(m.fat),
       TO_NUMBER(m.turbidity),
       TO_NUMBER(m.colour),
       g.grade_id
  FROM stg_milk_raw        m
  JOIN stg_operational_raw o ON TO_NUMBER(o.quality_row_id) = m.stg_id
  JOIN grades              g ON g.grade_code = m.grade
 WHERE m.grade IS NOT NULL;
COMMIT;

SELECT COUNT(*) AS quality_test_count FROM quality_tests;

PROMPT ============================================================
PROMPT FINAL SUMMARY
PROMPT ============================================================
SELECT 'cooperatives' AS tbl, COUNT(*) AS cnt FROM cooperatives
UNION ALL SELECT 'grades',         COUNT(*) FROM grades
UNION ALL SELECT 'farmers',        COUNT(*) FROM farmers
UNION ALL SELECT 'cooling_tanks',  COUNT(*) FROM cooling_tanks
UNION ALL SELECT 'deliveries',     COUNT(*) FROM deliveries
UNION ALL SELECT 'quality_tests',  COUNT(*) FROM quality_tests
UNION ALL SELECT 'farmer_payouts', COUNT(*) FROM farmer_payouts
UNION ALL SELECT 'audit_log',      COUNT(*) FROM audit_log;