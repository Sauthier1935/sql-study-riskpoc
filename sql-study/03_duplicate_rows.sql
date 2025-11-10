-- Find duplicate rows

-- Problem:
-- Find transactions where the same customer, timestamp, and amount appear more than once.

SELECT customer_id
        ,ts
        ,amount
        ,COUNT(*) AS duplicates
FROM dbo.transactions
GROUP BY customer_id, ts, amount
HAVING COUNT(*) > 1; -- The database does not have duplicates.

-- Explanation
-- Grouping and counting lets you detect duplicates when count > 1.

