-- Name: NAHIMANA Melissa | Student ID: 29686 | Group: I | Project: DairyGuard
-- Run as: MELISSA_ADMIN in PDB i_29686_melissa_dairyguard_db
-- Purpose: Validate loaded data - row counts, orphan checks, joins, GROUP BY, subquery.

SET FEEDBACK ON

PROMPT ============================================================
PROMPT 1. ROW COUNT COMPARISON (staging vs target)
PROMPT ============================================================
SELECT 'staging_milk'           AS source,  COUNT(*) AS cnt FROM stg_milk_raw
UNION ALL SELECT 'target_quality_tests',         COUNT(*) FROM quality_tests
UNION ALL SELECT 'staging_operational',          COUNT(*) FROM stg_operational_raw
UNION ALL SELECT 'target_deliveries',            COUNT(*) FROM deliveries;
-- Expected: staging_milk = target_quality_tests = 1059, staging_op = target_deliveries = 1059

PROMPT ============================================================
PROMPT 2. ORPHAN CHECK (child rows without parent)
PROMPT ============================================================
SELECT 'quality_tests with no delivery'  AS check_name, COUNT(*) AS orphan_count
  FROM quality_tests qt
 WHERE NOT EXISTS (SELECT 1 FROM deliveries d WHERE d.delivery_id = qt.delivery_id)
UNION ALL
SELECT 'deliveries with no farmer',      COUNT(*)
  FROM deliveries d
 WHERE NOT EXISTS (SELECT 1 FROM farmers f WHERE f.farmer_id = d.farmer_id)
UNION ALL
SELECT 'deliveries with no tank',        COUNT(*)
  FROM deliveries d
 WHERE NOT EXISTS (SELECT 1 FROM cooling_tanks t WHERE t.tank_id = d.tank_id)
UNION ALL
SELECT 'farmers with no cooperative',    COUNT(*)
  FROM farmers f
 WHERE NOT EXISTS (SELECT 1 FROM cooperatives c WHERE c.coop_id = f.coop_id)
UNION ALL
SELECT 'tanks with no cooperative',      COUNT(*)
  FROM cooling_tanks t
 WHERE NOT EXISTS (SELECT 1 FROM cooperatives c WHERE c.coop_id = t.coop_id)
UNION ALL
SELECT 'quality_tests with no grade',    COUNT(*)
  FROM quality_tests qt
 WHERE NOT EXISTS (SELECT 1 FROM grades g WHERE g.grade_id = qt.grade_id);
-- Expected: ALL 0

PROMPT ============================================================
PROMPT 3. CONSTRAINT STATUS
PROMPT ============================================================
SELECT status, validated, COUNT(*) AS constraint_count
  FROM user_constraints
 WHERE constraint_type IN ('P','R','U','C')
 GROUP BY status, validated;
-- Expected: ENABLED | VALIDATED | 86

PROMPT ============================================================
PROMPT 4. JOIN query - deliveries by grade
PROMPT ============================================================
SELECT g.grade_code,
       COUNT(*)                        AS delivery_count,
       ROUND(SUM(d.volume_litres), 1)  AS total_litres
  FROM deliveries       d
  JOIN quality_tests    qt ON qt.delivery_id = d.delivery_id
  JOIN grades           g  ON g.grade_id     = qt.grade_id
 GROUP BY g.grade_code
 ORDER BY g.grade_code;

PROMPT ============================================================
PROMPT 5. GROUP BY - top 10 farmers by total litres
PROMPT ============================================================
SELECT * FROM (
  SELECT f.farmer_code,
         COUNT(*)                       AS delivery_count,
         ROUND(SUM(d.volume_litres), 1) AS total_litres
    FROM deliveries d
    JOIN farmers f ON f.farmer_id = d.farmer_id
   GROUP BY f.farmer_code
   ORDER BY total_litres DESC
) WHERE ROWNUM <= 10;

PROMPT ============================================================
PROMPT 6. SUBQUERY - farmers who delivered more than average total litres
PROMPT ============================================================
SELECT f.farmer_code,
       ROUND(SUM(d.volume_litres), 1) AS total_litres
  FROM deliveries d
  JOIN farmers f ON f.farmer_id = d.farmer_id
 GROUP BY f.farmer_code
HAVING SUM(d.volume_litres) > (
    SELECT AVG(total_litres)
      FROM (SELECT SUM(d.volume_litres) AS total_litres
              FROM deliveries d
             GROUP BY d.farmer_id)
)
 ORDER BY total_litres DESC;

PROMPT ============================================================
PROMPT 7. View queries
PROMPT ============================================================
SELECT * FROM vw_delivery_quality_report WHERE ROWNUM <= 5;

SELECT * FROM vw_district_quality_summary;

PROMPT ============================================================
PROMPT 8. Verify views still exist and read-only blocks DML
PROMPT ============================================================
SELECT view_name FROM user_views ORDER BY view_name;

UPDATE vw_farmer_payout_report SET net_amount = 0 WHERE ROWNUM = 1;
-- Expected: ORA-42399: cannot perform a DML operation on a read-only view