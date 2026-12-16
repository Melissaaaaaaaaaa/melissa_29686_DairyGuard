-- Name: NAHIMANA Melissa | Student ID: 29686 | Group: I | Project: DairyGuard
-- Window function : SUM(SUM(...)) OVER (ORDER BY ...)
-- Business question: What is the cumulative yield trend across the year (per month)?
-- Decision it supports: adjust cooperative collection targets or cooling-tank capacity planning.

SELECT TO_CHAR(delivery_date, 'YYYY-MM')                                           AS month,
       ROUND(SUM(volume_litres), 1)                                                AS month_litres,
       ROUND(SUM(SUM(volume_litres)) OVER (ORDER BY TO_CHAR(delivery_date, 'YYYY-MM')), 1) AS running_total_litres
  FROM deliveries
 GROUP BY TO_CHAR(delivery_date, 'YYYY-MM')
 ORDER BY month;