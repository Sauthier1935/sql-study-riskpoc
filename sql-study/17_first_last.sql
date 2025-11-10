-- First and last transaction per user

-- Problem
-- Find each customer’s first and last transaction ID.

SELECT customer_id
       ,MIN(ts) AS first_tx
       ,MAX(ts) AS last_tx
FROM dbo.transactions
GROUP BY customer_id;

-- Explanation
-- MIN() and MAX() quickly give the earliest and latest timestamps.