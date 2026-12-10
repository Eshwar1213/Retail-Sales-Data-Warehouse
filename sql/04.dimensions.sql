USE retail_dwh;

-- dim_customer

-- load
-- Expire old record using INTERVAL 1 DAY (SCD Type 2)
UPDATE dim_customer dc
JOIN clean_sales c ON dc.customer_id = c.customer_id
SET dc.end_date = DATE_SUB(c.order_date, INTERVAL 1 DAY), dc.is_current = 0
WHERE dc.is_current = 1
	AND dc.customer_city <> c.customer_city
    AND c.order_date = (SELECT MAX(c2.order_date) FROM clean_sales c2 WHERE c2.customer_id = c.customer_id);


-- Insert new current record (SCD Type 2)
INSERT INTO dim_customer (customer_id, customer_name, customer_city, start_date)
SELECT DISTINCT c.customer_id, c.customer_name, c.customer_city,
				CASE WHEN EXISTS (SELECT 1 FROM dim_customer dc
									WHERE dc.customer_id = c.customer_id)
					THEN c.order_date 
				ELSE '1900-01-01' END
FROM clean_sales c
WHERE c.order_date = (SELECT MAX(c2.order_date) FROM clean_sales c2
						WHERE c2.customer_id = c.customer_id)
	AND NOT EXISTS (SELECT 1 FROM dim_customer dc2 
						WHERE dc2.customer_id = c.customer_id AND dc2.is_current = 1);


SELECT * FROM dim_customer;



-- dim_product

-- load
INSERT INTO dim_product (product_id, product_name, category)
SELECT DISTINCT c.product_id, c.product_name, c.category
FROM clean_sales c
WHERE NOT EXISTS (SELECT 1 FROM dim_product dp WHERE dp.product_id = c.product_id);

-- SCD Type 1 
UPDATE dim_product dp
JOIN clean_sales c ON dp.product_id = c.product_id
SET dp.product_name = c.product_name, dp.category = c.category
WHERE c.order_date = (SELECT MAX(c2.order_date) FROM clean_sales c2 
						WHERE c2.product_id = c.product_id);

SELECT * FROM dim_product;



-- dim_store

-- load
INSERT INTO dim_store (store_id, store_name)
SELECT DISTINCT c.store_id, c.store_name
FROM clean_sales c
WHERE NOT EXISTS (SELECT 1 FROM dim_store ds WHERE ds.store_id = c.store_id);

-- SCD TYPE 1
UPDATE dim_store ds
JOIN clean_sales c ON ds.store_id = c.store_id
SET ds.store_name = c.store_name
WHERE c.order_date = (SELECT MAX(c2.order_date) FROM clean_sales c2 WHERE c2.store_id = c.store_id);

SELECT * FROM dim_store;


-- dim_date

-- load 
INSERT INTO dim_date (date_key, full_date, year_number, quarter_number, month_number, month_name, day_name)
SELECT DISTINCT CAST(DATE_FORMAT(c.order_date, '%Y%m%d') AS UNSIGNED), c.order_date, YEAR(c.order_date), 
				QUARTER(c.order_date), MONTH(c.order_date), MONTHNAME(c.order_date), DAYNAME(c.order_date)
FROM clean_sales c
WHERE NOT EXISTS (SELECT 1 FROM dim_date dd WHERE dd.full_date = c.order_date);

SELECT * FROM dim_date;



