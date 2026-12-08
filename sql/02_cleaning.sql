USE retail_dwh;

TRUNCATE TABLE clean_sales;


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






-- Type	        Allows	                            Example
-- -----------------------------------------------------------
-- SIGNED	    negative, zero and positive	        -3, 0, 5
-- UNSIGNED	    zero and positive only	            0, 5, 2001





-- It makes the first letter capital and the rest small. Read it from the inside out, using Priya's messy value ' chennai ':

--      Step	                                Code	                Result
-- -------------------------------------------------------------------------------
-- 1.   Remove outer spaces	                    TRIM(customer_city)	    chennai
-- 2.   Take the first letter	                LEFT(..., 1)	        c
-- 3.   Make it capital	                        UPPER(...)	            C
-- 4.   Take from the 2nd letter to the end	    SUBSTRING(..., 2)	    hennai
-- 5.   Make that part small	                LOWER(...)	            hennai
-- 6.   Join the two parts	                    CONCAT('C', 'hennai')	Chennai