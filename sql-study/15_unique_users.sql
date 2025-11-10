-- Unique users by day

-- Problem:
-- Count how many distinct customers transacted each day.

SELECT ref_date
        ,COUNT(DISTINCT customer_id) AS unique_users
FROM dbo.transactions
GROUP BY ref_date;

-- Explanation
-- COUNT(DISTINCT …) counts unique values per group.