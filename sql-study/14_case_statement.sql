-- CASE statement

-- Problem
-- Classify transactions as Low, Medium, or High.

SELECT transaction_id
        ,amount
        ,CASE 
            WHEN amount < 100 THEN 'Low'
            WHEN amount < 1000 THEN 'Medium'
            ELSE 'High'
        END AS category
FROM dbo.transactions;

-- Explanation
-- CASE creates conditional categories.

