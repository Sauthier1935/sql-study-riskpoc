-- HAVING vs WHERE

-- Problem:
-- Find customers with at least 5 transactions above $10.

SELECT customer_id
        ,COUNT(*) AS tx_count
FROM dbo.transactions
WHERE 1 = 1
        AND amount > 10
GROUP BY customer_id
HAVING COUNT(*) >= 5;

-- Explanation
-- WHERE filters raw rows; HAVING filters after grouping.