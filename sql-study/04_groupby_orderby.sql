-- GROUP BY vs ORDER BY

-- Problem:
-- Show total transaction count by day and sort by newest first.

SELECT ref_date
        ,COUNT(*) AS total_tx
FROM dbo.transactions
GROUP BY ref_date
ORDER BY ref_date DESC; 

-- Explanation
-- GROUP BY aggregates rows; ORDER BY defines output order.
-- the 'DESC' command shows data in the table ordering by the last date update.