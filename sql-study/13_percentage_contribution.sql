-- Percentage contribution

-- Problem
-- Show each MCC’s contribution to total sales.

WITH totals AS (
                SELECT SUM(amount) AS grand_total 
                FROM dbo.transactions
                )
SELECT mcc
        ,SUM(amount) AS mcc_total
        ,100.0 * SUM(amount) / (SELECT grand_total FROM totals) AS pct
FROM dbo.transactions
GROUP BY mcc;

-- Explanation
-- Divides each MCC total by the grand total.