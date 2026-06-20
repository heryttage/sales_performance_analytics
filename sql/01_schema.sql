-- =====================================================================
-- Northwind Outfitters | Sales Performance Analytics
-- Schema for the cleaned sales orders dataset (PostgreSQL dialect)
-- =====================================================================
DROP TABLE IF EXISTS sales_orders;

CREATE TABLE sales_orders (
    order_id        VARCHAR(20) PRIMARY KEY,
    customer_id     VARCHAR(20),
    order_date      DATE,
    channel         VARCHAR(20),   -- Online / Retail Store / Marketplace / B2B Wholesale
    region          VARCHAR(15),
    country         VARCHAR(20),
    category        VARCHAR(20),
    product         VARCHAR(40),
    units           INT,
    unit_price      NUMERIC(10,2),
    discount_pct    NUMERIC(4,2),
    revenue         NUMERIC(12,2),
    cost            NUMERIC(12,2),
    sales_rep       VARCHAR(40),   -- NULL for Online / Marketplace
    payment_method  VARCHAR(25),
    customer_tier   VARCHAR(10),
    gross_margin    NUMERIC(12,2)
);
-- \copy sales_orders FROM 'data/sales_clean.csv' WITH (FORMAT csv, HEADER true);
