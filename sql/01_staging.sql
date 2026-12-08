USE retail_dwh;

TRUNCATE TABLE stg_sales;

SELECT * FROM stg_sales;





-- Workflow

--      Stage	        Cooking	                        Your project
--     -------------------------------------------------------------------------------
-- 1.   CSV file	    buy vegetables	                raw data arrives
-- 2.   Staging	        put them on the table	        stg_sales
-- 3.   Cleaning	    wash them, throw out bad ones	clean_sales, rejected_sales
-- 4.   Dimensions	    sort the ingredients	        customer, product, store, date
-- 5.   Fact	        cook the dish	                fact_sales
-- 6.   Reports	        serve	                        your queries