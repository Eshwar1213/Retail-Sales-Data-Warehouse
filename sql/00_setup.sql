CREATE DATABASE retail_dwh;
USE retail_dwh;

-- Staging Table
CREATE TABLE stg_sales (
	order_id VARCHAR(50), 
    order_date VARCHAR(50),
    customer_id VARCHAR(50),
    customer_name VARCHAR(50),
    customer_city VARCHAR(50),
    product_id VARCHAR(50),
    product_name VARCHAR(50),
    category VARCHAR(50),
    store_id VARCHAR(50),
    store_name VARCHAR(50),
    quantity VARCHAR(50),
    unit_price VARCHAR(50)
);


-- Why staging table create only in VARCHAR?
-- Because staging's only job is to receive the file exactly as it arrives. We check and convert it afterwards.

-- Clean Table
CREATE TABLE clean_sales (
	order_id INT PRIMARY KEY, 
    order_date DATE,
    customer_id INT,
    customer_name VARCHAR(50),
    customer_city VARCHAR(50),
    product_id INT,
    product_name VARCHAR(50),
    category VARCHAR(50),
    store_id INT,
    store_name VARCHAR(50),
    quantity INT,
    unit_price DECIMAL(10,2)
);


-- Reject Table
CREATE TABLE rejected_sales LIKE stg_sales;   -- same columns
ALTER TABLE rejected_sales ADD COLUMN reject_reason VARCHAR(100);




-- Dimension Tables
CREATE TABLE dim_customer (
	customer_key INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    customer_name VARCHAR(50),
    customer_city VARCHAR(50),
    start_date DATE,
    end_date DATE,
    is_current TINYINT DEFAULT 1
);

-- Customer Full load
INSERT INTO dim_customer (customer_id, customer_name, customer_city, start_date)
SELECT DISTINCT c.customer_id, c.customer_name, c.customer_city, '1900-01-01'
FROM clean_sales c
WHERE c.order_id = (SELECT MAX(c2.order_id) FROM clean_sales c2
                    WHERE c2.customer_id = c.customer_id);




CREATE TABLE dim_product (
	product_key INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL UNIQUE,
    product_name VARCHAR(50),
    category VARCHAR(50)
);




CREATE TABLE dim_store (
	store_key INT AUTO_INCREMENT PRIMARY KEY,
    store_id INT NOT NULL UNIQUE,
    store_name VARCHAR(50)
);




CREATE TABLE dim_date (
	date_key INT PRIMARY KEY,
    full_date DATE,
    year_number INT,
    quarter_number INT,
    month_number INT,
    month_name VARCHAR(50),
    day_name VARCHAR(50)
);



-- fact table 
CREATE TABLE fact_sales (
	order_id INT PRIMARY KEY,
    date_key INT,
    customer_key INT,
    product_key INT,
    store_key INT,
    quantity INT,
    unit_price DECIMAL(10,2),
    total_amount DECIMAL(12,2),
    FOREIGN KEY (date_key) REFERENCES dim_date(date_key),
    FOREIGN KEY (customer_key) REFERENCES dim_customer(customer_key),
    FOREIGN KEY (product_key) REFERENCES dim_product(product_key),
    FOREIGN KEY (store_key) REFERENCES dim_store(store_key)
);


-- we inserted sales_jan.csv Completed
-- move to sales_feb_mar.csv 


-- 01. truncate stg_sales 
TRUNCATE TABLE stg_sales;

-- 02. import via csv file 
SELECT * FROM stg_sales;

-- 03.truncate clean_sales 
TRUNCATE TABLE clean_sales;

-- cleaning sales_feb_mar record
INSERT INTO clean_sales 
SELECT DISTINCT 				     -- remove duplicate
	CAST(order_id AS UNSIGNED),      -- no negative value
    CAST(order_date AS DATE),	     -- convert to date
    CAST(customer_id AS UNSIGNED),	
    TRIM(customer_name),
    CONCAT(UPPER(LEFT(TRIM(customer_city),1)), LOWER(SUBSTRING(TRIM(customer_city),2))), -- fixes city in first letter upper balance lower format
    CAST(product_id AS UNSIGNED),
    TRIM(product_name),
    TRIM(category),
    CAST(store_id AS UNSIGNED),
    TRIM(store_name),
    CAST(quantity AS SIGNED),
    CAST(unit_price AS DECIMAL(10,2))
FROM stg_sales
WHERE customer_id <> ''						-- skips bad rows
	  AND CAST(quantity AS SIGNED) > 0;
      
SELECT * FROM clean_sales;



-- 04. add the rejected_sales record from sales_feb_mar
INSERT INTO rejected_sales
SELECT DISTINCT s.*,
		CASE 
			WHEN COALESCE(s.customer_id, '') = '' THEN 'Missing Customer id'
            ELSE 'Quantity is zero or negative'
		END
FROM stg_sales s
WHERE (COALESCE(s.customer_id, '') = '' OR CAST(s.quantity AS SIGNED) <= 0)
	  AND NOT EXISTS ( SELECT 1 FROM rejected_sales r
						WHERE r.order_id = s.order_id);
                        
SELECT * FROM rejected_sales;


-- 05. Run dimensions and fact to add the sales_feb_mar records
SELECT * FROM dim_customer;
SELECT * FROM dim_product;
SELECT * FROM dim_store;
SELECT * FROM dim_date;



INSERT INTO fact_sales (order_id, date_key, customer_key, product_key, store_key, quantity, unit_price, total_amount)
SELECT c.order_id, dd.date_key, dc.customer_key, dp.product_key, ds.store_key, c.quantity, c.unit_price, (c.quantity * c.unit_price)
FROM clean_sales c
JOIN dim_date dd ON dd.full_date = c.order_date
JOIN dim_customer dc ON dc.customer_id = c.customer_id AND c.order_date >= dc.start_date
                    AND (dc.end_date IS NULL OR c.order_date <= dc.end_date)
JOIN dim_product dp ON dp.product_id = c.product_id
JOIN dim_store ds ON ds.store_id = c.store_id
WHERE NOT EXISTS (SELECT 1 FROM fact_sales fs WHERE fs.order_id = c.order_id);

-- Customer Arun has 2 records with different order_id So insert code changed

-- Order 2001 (Jan) keeps customer_key 1, Arun's Salem row.
-- Order 2004 (Feb) uses customer_key 4, his Coimbatore row.

SELECT * FROM fact_sales;