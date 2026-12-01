
-- checking duplicates
SELECT cst_id , COUNT(*) FROM 
	(SELECT 
		cci.cst_id ,
		cci.cst_key ,
		cci.cst_firstname ,
		cci.cst_lastname ,
		cci.cst_marital_status ,
		CASE 
			WHEN cci.cst_gndr != 'n/a' THEN cci.cst_gndr 
			ELSE COALESCE (eca.gen, 'n/a')
		END AS gndr ,
		cci.cst_create_date ,
		eca.bdate ,
		ela.cntry 
	FROM silver.crm_cust_info AS cci 
	LEFT JOIN silver.erp_cust_az12 AS eca 
	ON cci.cst_key = eca.cid 
	LEFT JOIN silver.erp_loc_a101 AS ela 
	ON cci.cst_key = ela.cid 
)t GROUP BY t.cst_id 
HAVING COUNT(*) > 1;

-- gndr duplicated
SELECT DISTINCT
	cci.cst_gndr ,
	eca.gen ,
	CASE 
		WHEN cci.cst_gndr != 'n/a' THEN cci.cst_gndr 
		ELSE COALESCE (eca.gen, 'n/a')
	END AS gn
FROM silver.crm_cust_info AS cci 
LEFT JOIN silver.erp_cust_az12 AS eca 
ON cci.cst_key = eca.cid 
LEFT JOIN silver.erp_loc_a101 AS ela 
ON cci.cst_key = ela.cid
ORDER BY 1,2;