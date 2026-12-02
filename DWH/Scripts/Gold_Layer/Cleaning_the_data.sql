-- ==========================================
-- ============= dim_customers ==============
-- ==========================================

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


-- ==========================================
-- ============== dim_products ==============
-- ==========================================
SELECT 
	ROW_NUMBER() OVER (ORDER BY cpi.prd_start_dt ,cpi.prd_key ) AS product_key ,
	cpi.prd_id AS product_id,
	cpi.prd_key AS product_number,
	cpi.prd_nm AS product_name,
	cpi.cat_id AS category_id,
	epcgv.cat AS category,
	epcgv.subcat AS subcategory,
	epcgv.maintenance ,
	cpi.prd_cost AS product_cost,
	cpi.prd_line AS product_line,
	cpi.prd_start_dt AS product_start_date
FROM silver.crm_prd_info cpi 
LEFT JOIN silver.erp_px_cat_g1v2 epcgv 
ON cpi.cat_id = epcgv.id 
WHERE cpi.prd_end_dt IS NULL -- Filter out all historical data
;

-- checking duplicates 
SELECT prd_key, COUNT(*) FROM ( 
SELECT 
	cpi.prd_id ,
	cpi.cat_id ,
	cpi.prd_key ,
	cpi.prd_nm ,
	cpi.prd_cost ,
	cpi.prd_line ,
	cpi.prd_start_dt ,
	epcgv.cat ,
	epcgv.subcat ,
	epcgv.maintenance 
FROM silver.crm_prd_info cpi 
LEFT JOIN silver.erp_px_cat_g1v2 epcgv 
ON cpi.cat_id = epcgv.id 
WHERE cpi.prd_end_dt IS NULL 
)t GROUP BY t.prd_key 
HAVING COUNT(*) > 1;

SELECT 
	*
FROM silver.crm_prd_info cpi ;



-- ==========================================
-- =============== fact sales ===============
-- ==========================================

SELECT 
	csd.sls_ord_num AS order_number,
	dp.product_key ,
	dc.customer_key ,
	csd.sls_order_dt AS order_date,
	csd.sls_ship_dt AS shipping_date,
	csd.sls_due_dt AS due_date,
	csd.sls_sales AS sales_amount,
	csd.sls_quantity AS quantity,
	csd.sls_price AS price
FROM silver.crm_sales_details csd 
LEFT JOIN gold.dim_products dp 
ON csd.sls_prd_key = dp.product_number 
LEFT JOIN gold.dim_customers dc 
ON csd.sls_cust_id = dc.customer_id ;