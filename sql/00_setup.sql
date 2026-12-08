CREATE DATABASE retail_dwh;
USE retail_dwh;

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