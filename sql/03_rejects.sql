USE retail_dwh;


INSERT INTO rejected_sales
SELECT DISTINCT s.*,
		CASE 
			WHEN COALESCE(s.customer_id, '') = '' THEN 'Missing Customer id'
            ELSE 'Quantity is zero or negative'
		END
FROM stg_sales s
WHERE (COALESCE(s.customer_id, '') = '' OR CAST(s.quantity AS SIGNED) <= 0)
	  AND NOT EXISTS ( SELECT 1 FROM rejected_sales r
						WHERE r.order_id = s.order_id );
                        

SELECT * FROM rejected_sales;