USE retail_dwh;

-- load
INSERT INTO fact_sales (order_id, date_key, customer_key, product_key, store_key, quantity, unit_price, total_amount)
SELECT c.order_id, dd.date_key, dc.customer_key, dp.product_key, ds.store_key, c.quantity, c.unit_price, (c.quantity * c.unit_price)
FROM clean_sales c
JOIN dim_date dd ON dd.full_date = c.order_date
JOIN dim_customer dc ON dc.customer_id = c.customer_id
JOIN dim_product dp ON dp.product_id = c.product_id
JOIN dim_store ds ON ds.store_id = c.store_id
WHERE NOT EXISTS (SELECT 1 FROM fact_sales fs WHERE fs.order_id = c.order_id);

SELECT * FROM fact_sales;