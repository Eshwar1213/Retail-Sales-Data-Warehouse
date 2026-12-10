USE retail_dwh;


-- 01. Total sales for each city.
SELECT dc.customer_city, SUM(fs.total_amount) as total_sales
FROM fact_sales fs
JOIN dim_customer dc ON fs.customer_key = dc.customer_key
GROUP BY dc.customer_city
ORDER BY total_sales DESC;


-- 02. Total sales for each category.
SELECT dp.category, SUM(fs.total_amount) as total_sales
FROM fact_sales fs
JOIN dim_product dp ON fs.product_key = dp.product_key
GROUP BY dp.category
ORDER BY total_sales DESC;


-- 03. Total sales for each month name, in calendar order.
SELECT dd.month_name, SUM(fs.total_amount) as total_sales
FROM fact_sales fs
JOIN dim_date dd ON fs.date_key = dd.date_key
GROUP BY dd.year_number, dd.month_number, dd.month_name
ORDER BY dd.year_number, dd.month_number;


-- 04. The top 2 products by total sales.
SELECT dp.product_name, SUM(fs.total_amount) as total_sales
FROM fact_sales fs
JOIN dim_product dp ON fs.product_key = dp.product_key
GROUP BY dp.product_name
ORDER BY total_sales DESC
LIMIT 2;
