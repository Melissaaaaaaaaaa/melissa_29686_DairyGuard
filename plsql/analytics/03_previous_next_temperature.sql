-- Name: NAHIMANA Melissa | Student ID: 29686 | Group: I | Project: DairyGuard
-- Window function : LAG() OVER (PARTITION BY ... ORDER BY ...)
-- Business question: Which deliveries show a sudden temperature jump per farmer — a sign of cold-chain failure?
-- Decision it supports: flag the tank for inspection, follow up with that farmer.

SELECT d.delivery_id,
       f.farmer_code,
       d.delivery_date,
       qt.temperature_c,
       LAG(qt.temperature_c) OVER (PARTITION BY d.farmer_id ORDER BY d.delivery_date) AS prev_temp,
       qt.temperature_c - LAG(qt.temperature_c) OVER (PARTITION BY d.farmer_id ORDER BY d.delivery_date) AS temp_jump
  FROM deliveries    d
  JOIN farmers       f  ON f.farmer_id  = d.farmer_id
  JOIN quality_tests qt ON qt.delivery_id = d.delivery_id
 ORDER BY ABS(qt.temperature_c - LAG(qt.temperature_c) OVER (PARTITION BY d.farmer_id ORDER BY d.delivery_date)) DESC NULLS LAST
 FETCH FIRST 15 ROWS ONLY;