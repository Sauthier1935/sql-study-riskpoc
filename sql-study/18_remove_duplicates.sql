-- Remove duplicates

-- Problem:
-- Keep only the most recent transaction if duplicates exist.

-- Step 1: Build a tiny table with duplicates

DROP TABLE IF EXISTS #tx;
CREATE TABLE #tx (
    transaction_id  varchar(24)  NOT NULL,
    customer_id     varchar(8)   NOT NULL,
    ts              datetime2     NOT NULL,
    amount          decimal(18,2) NOT NULL
);

-- two duplicates on (customer_id, ts, amount):
-- keep the one with the "latest" transaction_id
INSERT INTO #tx (transaction_id, customer_id, ts, amount) VALUES
('T0001A', 'C000001', '2025-11-01T10:00:00', 10.00),
('T0001B', 'C000001', '2025-11-01T10:00:00', 10.00),  -- dup of line above
('T0002A', 'C000002', '2025-11-01T11:00:00', 20.00),
('T0002B', 'C000002', '2025-11-01T11:00:00', 20.00),  -- dup of line above
('T0003A', 'C000003', '2025-11-01T12:00:00', 30.00);  -- unique

SELECT * FROM #tx ORDER BY customer_id, ts, transaction_id;

-- Step 2: Preview what would be deleted (nothing removed yet)

;WITH ranked AS (
    SELECT *
         , ROW_NUMBER() OVER (
               PARTITION BY customer_id, ts, amount
               ORDER BY      transaction_id DESC          -- keep the "latest" id
          ) AS rn
    FROM #tx
)
SELECT *
FROM ranked
WHERE rn > 1;   -- these are the extras

-- Step 3: Safe delete (backup extras, delete only rn>1)

BEGIN TRAN;
-- Rank into a temp object we can reuse
;WITH ranked AS (
    SELECT *
         , ROW_NUMBER() OVER (
               PARTITION BY customer_id, ts, amount
               ORDER BY      transaction_id DESC
          ) AS rn
    FROM #tx
)
SELECT *
INTO #ranked
FROM ranked;

-- Backup duplicates (so we don't lose data)
DROP TABLE IF EXISTS #tx_dupes_backup;
SELECT *
INTO #tx_dupes_backup
FROM #ranked
WHERE rn > 1;

-- Delete only the extras
DELETE t
FROM #tx AS t
WHERE t.transaction_id IN (
    SELECT transaction_id
    FROM #ranked
    WHERE rn > 1
);

-- How many were deleted?
SELECT @@ROWCOUNT AS deleted_rows;
-- Inspect remaining data
SELECT * FROM #tx ORDER BY customer_id, ts, transaction_id;
-- Keep ROLLBACK while testing; switch to COMMIT when happy
ROLLBACK TRAN;

-- Explanation
-- ROW_NUMBER() identifies duplicates, keeping only rn=1.

-- What’s happening

-- We simulate duplicates in #tx by inserting same (customer_id, ts, amount) 
-- with different transaction_ids.
-- ROW_NUMBER() partitions by the business key (customer_id, ts, amount) and 
-- orders by transaction_id DESC so rn = 1 is the one we keep.
-- We backup rows with rn > 1 to #tx_dupes_backup.
-- We delete only those extras from #tx.