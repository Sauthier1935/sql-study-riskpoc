-- Calculate median

-- Problem:
-- Find the median transaction amount in the database.

-- Global median amount (single row)
SELECT DISTINCT
  PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY amount)
    OVER () AS median_amount
FROM dbo.transactions;

-- Also useful:
-- Median amount by ref_date (one row per day)
SELECT DISTINCT
  ref_date,
  PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY amount)
    OVER (PARTITION BY ref_date) AS median_amount
FROM dbo.transactions
ORDER BY ref_date;

-- If you can’t use PERCENTILE_CONT (manual median)
-- Manual median without PERCENTILE_CONT
WITH ordered AS (
  SELECT
    amount,
    ROW_NUMBER() OVER (ORDER BY amount)        AS rn,
    COUNT(*)    OVER ()                        AS n
  FROM dbo.transactions
)
SELECT AVG(1.0 * amount) AS median_amount
FROM ordered
WHERE 1 = 1
        AND rn IN ( (n + 1) / 2, (n + 2) / 2 );   -- handles odd/even counts

-- Median vs Mean (average)

/*Mean (average) = SUM(amount) / COUNT(amount)
Uses all values.
Sensitive to outliers (a few huge amounts can pull it up).
Median = the middle value after sorting (50th percentile).
Ignores magnitude of extremes.
Robust to outliers — better for “typical” value.

Tiny example:
Amounts: 10, 12, 13, 14, 1000
Mean = (10+12+13+14+1000)/5 = 209.8 (skewed by 1000)
Median = 13 (the middle value)
When to use what
Use median for “typical customer ticket” / robust monitoring.
Use mean for financial totals per unit, forecasting with symmetric data, etc.*/

-- Mean (Average) Transaction Amount

-- Problem
-- Find the average (mean) transaction amount to understand the general spending level.

SELECT 
  AVG(amount) AS mean_amount
FROM dbo.transactions;

-- Explanation
-- AVG() adds all transaction amounts and divides by the number of rows —
-- mathematically it’s the same as SUM(amount) / COUNT(amount).