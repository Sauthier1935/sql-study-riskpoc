-- LAG and LEAD

-- Problem:
-- Compare each transaction’s amount to the previous one for the same user.

SELECT customer_id
        ,ts
        ,amount
       ,LAG(amount)  OVER (PARTITION BY customer_id ORDER BY ts) AS prev_amount
       ,LEAD(amount) OVER (PARTITION BY customer_id ORDER BY ts) AS next_amount
FROM dbo.transactions;

-- Explanation
-- LAG and LEAD access previous and next row values.