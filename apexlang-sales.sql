-- Run once as the data owner in the workshop database.
-- Creates a read-only view with 6 fictional stores and 24 months of sales.
CREATE VIEW lab_sales_v AS
WITH stores (store_id, store_name, region, annual_change) AS (
    SELECT 1, 'サンプル店01', '北エリア', -90 FROM dual UNION ALL
    SELECT 2, 'サンプル店02', '北エリア',  30 FROM dual UNION ALL
    SELECT 3, 'サンプル店03', '中央エリア',  50 FROM dual UNION ALL
    SELECT 4, 'サンプル店04', '中央エリア', -70 FROM dual UNION ALL
    SELECT 5, 'サンプル店05', '南エリア',   0 FROM dual UNION ALL
    SELECT 6, 'サンプル店06', '南エリア',  85 FROM dual
),
months AS (
    SELECT CAST(
               DATE '2024-01-01' + NUMTOYMINTERVAL(LEVEL - 1, 'MONTH')
               AS DATE
           ) AS sales_month
      FROM dual
   CONNECT BY LEVEL <= 24
)
SELECT m.sales_month,
       s.store_id,
       s.store_name,
       s.region,
       750 + 95 * s.store_id + 15 * EXTRACT(MONTH FROM m.sales_month)
           + CASE
                 WHEN m.sales_month >= DATE '2025-01-01' THEN s.annual_change
                 ELSE 0
             END AS sales_copies
  FROM months m
 CROSS JOIN stores s
WITH READ ONLY;
