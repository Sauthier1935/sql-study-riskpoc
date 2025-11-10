-- Split a column

-- Problem
-- Extract parts of the transaction ID string.

SELECT transaction_id
       ,SUBSTRING(transaction_id, 2, 6) AS prefix
       ,RIGHT(transaction_id, 4) AS suffix
FROM dbo.transactions;

-- Explanation
-- SUBSTRING and RIGHT extract portions of text values.