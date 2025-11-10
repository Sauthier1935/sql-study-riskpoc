-- Time difference

-- Problem:
-- Calculate seconds between consecutive transactions per user.

SELECT customer_id
        ,ts
        ,DATEDIFF(SECOND,
                    LAG(ts) OVER (PARTITION BY customer_id ORDER BY ts), ts) AS seconds_diff
FROM dbo.transactions;

-- Explanation
-- DATEDIFF computes the gap between consecutive timestamps.