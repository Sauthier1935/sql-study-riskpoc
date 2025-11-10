-- Delete duplicate rows

-- Problem:
-- Remove repeated transactions by customer and timestamp.

-- Step 0 — Build a tiny table WITH duplicates
DROP TABLE IF EXISTS #tx;
CREATE TABLE #tx (
    transaction_id  varchar(24)  NOT NULL,
    customer_id     varchar(8)   NOT NULL,
    ts              datetime2     NOT NULL,
    amount          decimal(18,2) NOT NULL
);

-- duplicates on (customer_id, ts, amount): keep the highest transaction_id
INSERT INTO #tx (transaction_id, customer_id, ts, amount) VALUES
('T0001A', 'C000001', '2025-11-01T10:00:00', 10.00),
('T0001B', 'C000001', '2025-11-01T10:00:00', 10.00),  -- dup of above
('T0002A', 'C000002', '2025-11-01T11:00:00', 20.00),
('T0002B', 'C000002', '2025-11-01T11:00:00', 20.00),  -- dup of above
('T0003A', 'C000003', '2025-11-01T12:00:00', 30.00);  -- unique

-- Preview
SELECT * FROM #tx ORDER BY customer_id, ts, transaction_id;

-- Step 1: See which rows are duplicates (nothing deleted yet)
SELECT
    customer_id
   ,ts
   ,amount
   ,COUNT(*) AS cnt
FROM #tx
GROUP BY customer_id, ts, amount
HAVING COUNT(*) > 1;

-- Step 2: Safe delete WITHOUT ROW_NUMBER(): keep the "latest" id
BEGIN TRAN;

-- Optional backup of rows that WILL be removed
DROP TABLE IF EXISTS #tx_dupes_backup;
SELECT t.*
INTO #tx_dupes_backup
FROM #tx t
WHERE EXISTS (
    SELECT 1
    FROM #tx t2
    WHERE 1 = 1
            AND t2.customer_id = t.customer_id
            AND t2.ts = t.ts
            AND t2.amount = t.amount
            AND t2.transaction_id > t.transaction_id   -- there is a newer twin
);

-- Delete all rows for which there exists a newer twin (keeps the max id)
DELETE t
FROM #tx t
WHERE EXISTS (
    SELECT 1
    FROM #tx t2
    WHERE 1 = 1
            AND t2.customer_id = t.customer_id
            AND t2.ts = t.ts
            AND t2.amount = t.amount
            AND t2.transaction_id > t.transaction_id
);

-- How many were deleted?
SELECT @@ROWCOUNT AS deleted_rows;
-- Check result
SELECT * FROM #tx ORDER BY customer_id, ts, transaction_id;
-- While testing:
ROLLBACK TRAN;
-- When satisfied:
-- COMMIT TRAN;

-- Why this works (no window functions)

-- The duplicate key is (customer_id, ts, amount).
-- For any row t, if there exists another row t2 with the same key and 
-- a higher transaction_id, then t is not the latest → delete it.
-- This keeps exactly one row per duplicate group (the one with maximum transaction_id), 
-- and requires no ROW_NUMBER().