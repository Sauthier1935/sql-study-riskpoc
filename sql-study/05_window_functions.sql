-- Window functions

-- Problem:
-- Show each transaction with the running total per customer.

SELECT 
  customer_id
  ,ref_date
  ,amount,
  SUM(amount) OVER (PARTITION BY customer_id ORDER BY ref_date) AS running_total
FROM dbo.transactions;

-- Explanation
-- SUM() OVER() accumulates values by customer without collapsing rows.