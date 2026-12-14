-- Run with psql from the project root, so the relative paths below resolve:
--   psql -U postgres -d retail -f sql/02_load_data.sql
-- \copy reads the files on your machine, so it needs no special server permissions.

TRUNCATE raw.transactions;

\copy raw.transactions(invoice, stock_code, description, quantity, invoice_date, price, customer_id, country) FROM 'data/retail_2009_2010.csv' WITH (FORMAT CSV, HEADER true, ENCODING 'UTF8')

\copy raw.transactions(invoice, stock_code, description, quantity, invoice_date, price, customer_id, country) FROM 'data/retail_2010_2011.csv' WITH (FORMAT CSV, HEADER true, ENCODING 'UTF8')