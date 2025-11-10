-- Rank users by spend

-- Problem:
-- Rank customers by total transaction amount.

SELECT customer_id
        ,SUM(amount) AS total_amount
        ,RANK() OVER (ORDER BY SUM(amount) DESC) AS rnk
FROM dbo.transactions
GROUP BY customer_id;

-- Explanation
-- Ranks customers by their total spending.