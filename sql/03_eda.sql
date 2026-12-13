-- Date range
SELECT MIN(invoice_date), MAX(invoice_date) FROM raw.transactions;

-- Rows missing a customer 
SELECT COUNT(*) FROM raw.transactions WHERE customer_id IS NULL;

-- Cancellations
SELECT COUNT(*) FROM raw.transactions WHERE invoice LIKE 'C%';

-- Top countries
SELECT country, COUNT(*) AS n FROM raw.transactions
GROUP BY country ORDER BY n DESC LIMIT 10;

-- Exact duplicate rows
SELECT SUM(n - 1) AS duplicate_rows
FROM (SELECT COUNT(*) AS n FROM raw.transactions
      GROUP BY invoice, stock_code, description, quantity,
               invoice_date, price, customer_id, country) g;

-- Stock codes that aren't regular products (regular codes start with 5 digits)
SELECT stock_code, MIN(description) AS example, COUNT(*) AS n
FROM raw.transactions
WHERE stock_code !~ '^[0-9]{5}'
GROUP BY stock_code ORDER BY n DESC;