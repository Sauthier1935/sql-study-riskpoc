-- Pivot table

-- Problem:
-- Show number of transactions per channel per day.

SELECT ref_date
        ,[POS]
        ,[Ecommerce]
        ,[ATM]
        ,[Contactless]
FROM (
  SELECT ref_date, channel FROM dbo.transactions
) src
PIVOT (COUNT(channel) FOR channel IN ([POS],[Ecommerce],[ATM],[Contactless])) p;

-- Explanation
-- PIVOT converts channel values into columns.