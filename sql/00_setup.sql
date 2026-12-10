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