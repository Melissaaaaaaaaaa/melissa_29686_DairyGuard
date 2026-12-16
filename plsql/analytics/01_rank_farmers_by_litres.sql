-- Name: NAHIMANA Melissa | Student ID: 29686 | Group: I | Project: DairyGuard
-- Window function : RANK() OVER (ORDER BY ...)
-- Business question: Which farmers delivered the most milk overall? Who qualifies for the Grade A bonus?

SELECT f.farmer_code,
       ROUND(SUM(d.volume_litres), 1)                                              AS total_litres,
       RANK() OVER (ORDER BY SUM(d.volume_litres) DESC)                             AS litres_rank
  FROM farmers    f
  JOIN deliveries d ON d.farmer_id = f.farmer_id
 GROUP BY f.farmer_code
 ORDER BY litres_rank
 FETCH FIRST 15 ROWS ONLY;