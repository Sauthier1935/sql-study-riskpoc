-- Cumulative sum

-- Problem:
-- Show cumulative total of daily revenue.

SELECT ref_date
        ,SUM(SUM(amount)) OVER (ORDER BY ref_date) AS cumulative_revenue
FROM dbo.transactions
GROUP BY ref_date;

-- Explanation
-- Aggregates by day and cumulatively sums results.