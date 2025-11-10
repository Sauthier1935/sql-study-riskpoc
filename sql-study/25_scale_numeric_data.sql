-- Scale numeric data (0–1)

-- Problem:
-- Normalize transaction amounts between 0 and 1.

WITH bounds AS (
                SELECT MIN(amount) AS min_a
                       ,MAX(amount) AS max_a 
                FROM dbo.transactions
                )
SELECT amount
        ,(amount - min_a) * 1.0 / NULLIF(max_a - min_a, 0) AS scaled
FROM dbo.transactions, bounds;

-- Explanation
-- Transforms values into a 0–1 range using min–max scaling.