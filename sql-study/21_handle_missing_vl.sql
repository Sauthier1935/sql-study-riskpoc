-- Handle missing values

-- Problem:
-- Replace NULL values in currency and amount columns.

SELECT 
        ISNULL(currency, 'UNK') AS currency_fixed
        ,ISNULL(amount, 0) AS amount_fixed
FROM dbo.transactions;

-- Explanation
-- ISNULL provides default values for NULL fields.