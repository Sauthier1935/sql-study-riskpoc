-- INNER vs LEFT vs RIGHT JOIN

-- Problem:
-- Show customers and their credit limits. 
-- Then compare results when using INNER, LEFT, and RIGHT joins.

-- INNER: only matches
SELECT t.*, c.segment
FROM dbo.transactions t
    INNER JOIN dbo.customers c 
        ON c.customer_id = t.customer_id;

-- LEFT: keep left even without match
SELECT t.*, c.segment
FROM dbo.transactions t
    LEFT  JOIN dbo.customers c 
        ON c.customer_id = t.customer_id;

-- RIGHT: keep right even without match
SELECT t.*, c.segment
FROM dbo.transactions t
    RIGHT JOIN dbo.customers c 
        ON c.customer_id = t.customer_id;

-- Explanation
-- INNER returns only matching records.
-- LEFT keeps all customers, filling NULL where no match.
-- RIGHT does the opposite, showing unmatched credit limits.