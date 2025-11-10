-- Users with ≥5 transactions in a month

-- Problem
-- List customers with 5+ transactions in November 2025.

SELECT customer_id
FROM dbo.transactions
WHERE 1 = 1
        AND ref_date BETWEEN '2025-11-01' AND '2025-11-30'
GROUP BY customer_id
HAVING COUNT(*) >= 5;

-- Explanation
-- Combines date filtering with aggregation and HAVING.