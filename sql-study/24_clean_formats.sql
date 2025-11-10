-- Clean inconsistent formats

-- Problem:
-- Standardize country codes in uppercase and trimmed format.

SELECT customer_id
       ,UPPER(LTRIM(RTRIM(country))) AS clean_country
FROM dbo.customers;

-- Explanation
-- Trimming removes extra spaces; UPPER ensures consistent case.