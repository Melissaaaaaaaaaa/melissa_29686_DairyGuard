-- Name: NAHIMANA Melissa | Student ID: 29686 | Group: I | Project: DairyGuard
-- Run as: MELISSA_ADMIN in PDB i_29686_melissa_dairyguard_db
-- Purpose: Test queries — joins, GROUP BY, subqueries, view queries.

-- ============================================================
-- 1. JOIN - Delivery + farmer + cooperative + grade summary
-- ============================================================
SELECT d.delivery_id,
       d.delivery_date,
       d.delivery_session,
       f.farmer_code,
       co.coop_name,
       ct.tank_code,
       d.volume_litres,
       g.grade_code
  FROM deliveries       d
  JOIN farmers          f  ON f.farmer_id = d.farmer_id
  JOIN cooperatives     co ON co.coop_id  = f.coop_id
  JOIN cooling_tanks    ct ON ct.tank_id  = d.tank_id
  JOIN quality_tests    qt ON qt.delivery_id = d.delivery_id
  JOIN grades           g  ON g.grade_id  = qt.grade_id
 WHERE ROWNUM <= 20;

-- ============================================================
-- 2. JOIN - Deliveries by grade with totals
-- ============================================================
SELECT g.grade_code,
       COUNT(*)                        AS delivery_count,
       ROUND(SUM(d.volume_litres), 1)  AS total_litres,
       ROUND(AVG(qt.ph), 2)            AS avg_ph,
       ROUND(AVG(qt.temperature_c), 2) AS avg_temp
  FROM deliveries       d
  JOIN quality_tests    qt ON qt.delivery_id = d.delivery_id
  JOIN grades           g  ON g.grade_id     = qt.grade_id
 GROUP BY g.grade_code
 ORDER BY g.grade_code;

-- ============================================================
-- 3. GROUP BY - Deliveries per cooperative
-- ============================================================
SELECT co.coop_name,
       co.district,
       COUNT(DISTINCT d.delivery_id) AS delivery_count,
       COUNT(DISTINCT f.farmer_id)   AS farmer_count,
       ROUND(SUM(d.volume_litres), 1) AS total_litres
  FROM cooperatives     co
  JOIN farmers          f  ON f.coop_id  = co.coop_id
  JOIN deliveries       d  ON d.farmer_id = f.farmer_id
 GROUP BY co.coop_name, co.district
 ORDER BY total_litres DESC;

-- ============================================================
-- 4. GROUP BY - Monthly delivery totals (from delivery_date)
-- ============================================================
SELECT TO_CHAR(d.delivery_date, 'YYYY-MM') AS month,
       COUNT(*)                            AS delivery_count,
       ROUND(SUM(d.volume_litres), 1)      AS total_litres
  FROM deliveries d
 GROUP BY TO_CHAR(d.delivery_date, 'YYYY-MM')
 ORDER BY month;

-- ============================================================
-- 5. SUBQUERY - Farmers delivering above the average total litres
-- ============================================================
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

-- ============================================================
-- 6. SUBQUERY - Farmers who delivered low-grade milk
-- ============================================================
SELECT DISTINCT f.farmer_code, f.farmer_id
  FROM farmers f
 WHERE f.farmer_id IN (
     SELECT d.farmer_id
       FROM deliveries d
       JOIN quality_tests qt ON qt.delivery_id = d.delivery_id
       JOIN grades g         ON g.grade_id     = qt.grade_id
      WHERE g.grade_code = 'low'
 )
 ORDER BY f.farmer_code;

-- ============================================================
-- 7. VIEW queries
-- ============================================================
SELECT * FROM vw_delivery_quality_report WHERE ROWNUM <= 10;

SELECT * FROM vw_district_quality_summary;

SELECT * FROM vw_farmer_payout_report WHERE ROWNUM <= 5;