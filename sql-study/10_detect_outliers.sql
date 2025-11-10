-- Detect outliers

-- Problem:
-- Find transactions that are 3 standard deviations above or below daily average.

-- Step 1 — Create a small temp table with fake data
DROP TABLE IF EXISTS #sample_tx;
CREATE TABLE #sample_tx (
    ref_date DATE,
    amount DECIMAL(10,2)
);

INSERT INTO #sample_tx (ref_date, amount) VALUES
('2025-11-01', 10.00),
('2025-11-01', 12.00),
('2025-11-01', 11.00),
('2025-11-01', 13.00),
('2025-11-01', 100.00),   
('2025-11-01', 150.00);   -- outlier

SELECT * FROM #sample_tx;

-- Step 2 — Detect outliers (Z-score logic)
WITH stats AS (
    SELECT 
        ref_date
        ,AVG(amount) AS mean
        ,STDEV(amount) AS sd
    FROM #sample_tx
    GROUP BY ref_date
)
SELECT 
    t.ref_date
    ,t.amount
    ,s.mean
    ,s.sd
    ,ROUND(ABS((t.amount - s.mean) / NULLIF(s.sd,0)), 2) AS z_score
FROM #sample_tx t
    JOIN stats s ON t.ref_date = s.ref_date
WHERE 1 = 1
        AND ABS((t.amount - s.mean) / NULLIF(s.sd,0)) >= 1.5;  -- adjusted threshold

-- Explanation

-- The NULLIF(s.sd, 0) avoids division-by-zero errors.
-- For such a tiny dataset, 2 or 3 standard deviations may exclude even obvious outliers 
-- so ≥ 1.5 is more realistic here.