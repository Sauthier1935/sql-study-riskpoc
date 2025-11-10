USE RiskPOC;

-- Required session options
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET QUOTED_IDENTIFIER ON;
SET NUMERIC_ROUNDABORT OFF;

-- Parameters
DECLARE @N_CUSTOMERS INT = 2000;   -- customers
DECLARE @DAYS        INT = 30;     -- last N days
DECLARE @TX_PER_DAY  INT = 10000;  -- transactions per day
DECLARE @BATCH_TX    INT = 50000;  -- batch size
DECLARE @TODAY       DATE = CAST(GETDATE() AS DATE);

-- Switch to SIMPLE recovery during bulk load
IF (SELECT recovery_model_desc FROM sys.databases WHERE name = DB_NAME()) <> 'SIMPLE'
BEGIN
  PRINT 'Switching to SIMPLE recovery to speed up bulk inserts...';
  ALTER DATABASE CURRENT SET RECOVERY SIMPLE;
END

/* 0) Helpers */
IF OBJECT_ID('tempdb..#cust_map') IS NOT NULL DROP TABLE #cust_map;

;WITH N AS (
  SELECT TOP (@N_CUSTOMERS)
         ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS rn
  FROM sys.all_objects a CROSS JOIN sys.all_objects b
)
SELECT
  rn,
  customer_id = CONCAT('C', RIGHT('000000' + CAST(rn AS VARCHAR(6)), 6)),
  country     = CASE WHEN rn % 10 IN (0,1,2,3,4) THEN 'UK'
                     WHEN rn % 10 = 5 THEN 'IE'
                     WHEN rn % 10 = 6 THEN 'PT'
                     WHEN rn % 10 = 7 THEN 'ES'
                     ELSE 'BR' END
INTO #cust_map
FROM N;

/* 1) Customers and credit limits */
INSERT INTO dbo.customers (customer_id, full_name, segment, signup_date, country)
SELECT cm.customer_id,
       CONCAT('Customer_', cm.rn),
       CASE WHEN cm.rn % 10 = 0 THEN 'Enterprise'
            WHEN cm.rn % 3  = 0 THEN 'SMB'
            ELSE 'Retail' END,
       DATEADD(DAY, ABS(CHECKSUM(cm.rn)) % 670, '2023-01-01'),
       cm.country
FROM #cust_map cm
LEFT JOIN dbo.customers c ON c.customer_id = cm.customer_id
WHERE c.customer_id IS NULL;

DECLARE @ref_date DATE = @TODAY;

INSERT INTO dbo.credit_limits (customer_id, total_limit, cash_limit, ref_date)
SELECT cm.customer_id,
       500 + (ABS(CHECKSUM(cm.rn*31)) % 14500),
       100 + (ABS(CHECKSUM(cm.rn*17)) % 2900),
       @ref_date
FROM #cust_map cm
LEFT JOIN dbo.credit_limits cl
  ON cl.customer_id = cm.customer_id AND cl.ref_date = @ref_date
WHERE cl.customer_id IS NULL;

UPDATE cl
SET cash_limit = CASE WHEN cash_limit > total_limit * 0.8 THEN total_limit * 0.8 ELSE cash_limit END
FROM dbo.credit_limits cl
WHERE cl.ref_date = @ref_date;

/* 2) Holidays */
IF NOT EXISTS (SELECT 1 FROM dbo.holidays)
BEGIN
  INSERT INTO dbo.holidays(country, date_, name) VALUES
    ('UK','2025-01-01','New Year'),
    ('UK','2025-05-05','Early May Bank Holiday'),
    ('UK','2025-12-25','Christmas Day'),
    ('IE','2025-03-17','St Patrick''s Day'),
    ('PT','2025-06-10','Portugal Day'),
    ('ES','2025-10-12','Fiesta Nacional'),
    ('BR','2025-09-07','Independence Day'),
    ('BR','2025-12-25','Christmas Day');
END

/* 3) FX rates for last @DAYS days x 4 currencies */
;WITH D AS (
  SELECT TOP (@DAYS) DATEADD(DAY, -ROW_NUMBER() OVER (ORDER BY (SELECT 1)) + 1, @TODAY) AS date_
  FROM sys.all_objects
),
C AS (
  SELECT 'USD' AS currency, 0.78 AS base_rate UNION ALL
  SELECT 'EUR', 0.86 UNION ALL
  SELECT 'BRL', 0.13 UNION ALL
  SELECT 'GBP', 1.00
)
MERGE dbo.fx_rates AS t
USING (
  SELECT D.date_, C.currency,
         CAST(C.base_rate * (1 + ((ABS(CHECKSUM(D.date_, C.currency)) % 101) - 50) / 5000.0) AS DECIMAL(18,6)) AS gbp_rate
  FROM D CROSS JOIN C
) s
ON (t.date_ = s.date_ AND t.currency = s.currency)
WHEN NOT MATCHED THEN
  INSERT (date_, currency, gbp_rate) VALUES (s.date_, s.currency, s.gbp_rate);

/* 4) Transactions, batched */
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_transactions_refdate')
  CREATE INDEX IX_transactions_refdate ON dbo.transactions(ref_date) INCLUDE (amount, customer_id, currency, country);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_transactions_customer')
  CREATE INDEX IX_transactions_customer ON dbo.transactions(customer_id, ref_date);

DECLARE @d INT = 0;
WHILE @d < @DAYS
BEGIN
  DECLARE @day DATE = DATEADD(DAY, -@d, @TODAY);
  DECLARE @inserted INT = 0;

  WHILE @inserted < @TX_PER_DAY
  BEGIN
    DECLARE @chunk INT = CASE WHEN @TX_PER_DAY - @inserted > @BATCH_TX THEN @BATCH_TX ELSE @TX_PER_DAY - @inserted END;

    ;WITH N AS (
      SELECT TOP (@chunk)
             ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS rn,
             ABS(CHECKSUM(NEWID())) AS rnd
      FROM sys.all_objects a CROSS JOIN sys.all_objects b
    )
    INSERT INTO dbo.transactions (transaction_id, customer_id, ts, currency, amount, mcc, country, channel)
    SELECT
      -- robust, readable id: T + yyyymmdd + rn + 6-char guid suffix (no hyphens)
      CONCAT(
        'T',
        CONVERT(CHAR(8), @day, 112),
        RIGHT('000000' + CAST(n.rn AS VARCHAR(6)), 6),
        RIGHT(REPLACE(CONVERT(VARCHAR(36), NEWID()), '-', ''), 6)
      ),
      cm.customer_id,
      DATEADD(SECOND, (n.rn * 37) % 86400, CAST(@day AS DATETIME2)),
      CASE WHEN cm.country IN ('UK','IE') THEN CASE WHEN (n.rn % 2) = 0 THEN 'GBP' ELSE 'EUR' END
           WHEN cm.country IN ('PT','ES') THEN 'EUR'
           WHEN cm.country = 'BR' THEN CASE WHEN (n.rn % 2) = 0 THEN 'BRL' ELSE 'USD' END
           ELSE 'GBP' END,
      CAST(ROUND(EXP(3.2 + ((n.rnd % 700) / 1000.0)), 2) AS DECIMAL(18,2)),
      CASE n.rn % 8 WHEN 0 THEN '5411' WHEN 1 THEN '5812' WHEN 2 THEN '5999' WHEN 3 THEN '5732'
                    WHEN 4 THEN '4900' WHEN 5 THEN '4111' WHEN 6 THEN '6011' ELSE '4821' END,
      cm.country,
      CASE n.rn % 4 WHEN 0 THEN 'POS' WHEN 1 THEN 'Ecommerce' WHEN 2 THEN 'ATM' ELSE 'Contactless' END
    FROM N
    JOIN #cust_map cm
      ON cm.rn = 1 + (ABS(CHECKSUM(@day, n.rn)) % @N_CUSTOMERS);

    SET @inserted += @chunk;
  END

  PRINT CONCAT('Day ', CONVERT(varchar(10), @day), ': inserted ', @inserted, ' rows');
  SET @d += 1;
END

PRINT 'Seed complete.';
