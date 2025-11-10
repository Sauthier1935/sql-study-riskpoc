-- 7-day rolling average

-- Problem:
-- Calculate a 7-day rolling average of total daily transaction amount.

WITH daily AS (
  SELECT ref_date
        ,SUM(amount) AS day_total
  FROM dbo.transactions
  GROUP BY ref_date
)
SELECT ref_date
        ,AVG(day_total) OVER (ORDER BY ref_date ROWS BETWEEN 6 PRECEDING AND CURRENT ROW) AS avg_7d
FROM daily;

-- Explanation
-- ROWS BETWEEN 6 PRECEDING AND CURRENT ROW defines a 7-day window.