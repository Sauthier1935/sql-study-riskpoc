-- Second-highest value

-- Problem:
-- Find the second-highest transaction amount.

SELECT amount
FROM (
  SELECT DISTINCT amount, DENSE_RANK() OVER (ORDER BY amount DESC) AS rank
  FROM dbo.transactions
) x
WHERE 1 = 1
        AND rank = 2;

-- Explanation
-- DENSE_RANK() orders unique amounts and selects rank 2.
