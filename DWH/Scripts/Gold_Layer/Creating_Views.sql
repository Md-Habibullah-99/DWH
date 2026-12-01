CREATE VIEW gold.dim_customers AS 
SELECT 
	ROW_NUMBER() OVER (ORDER BY cci.cst_id) AS customer_key,
	cci.cst_id AS customer_id,
	cci.cst_key AS customer_number,
	cci.cst_firstname AS first_name,
	cci.cst_lastname AS last_name,
	ela.cntry AS country,
	cci.cst_marital_status AS marital_status,
	CASE 
		WHEN cci.cst_gndr != 'n/a' THEN cci.cst_gndr 
		ELSE COALESCE (eca.gen, 'n/a')
	END AS gender,
	eca.bdate AS date_of_birth,
	cci.cst_create_date AS create_date
FROM silver.crm_cust_info AS cci 
LEFT JOIN silver.erp_cust_az12 AS eca 
ON cci.cst_key = eca.cid 
LEFT JOIN silver.erp_loc_a101 AS ela 
ON cci.cst_key = ela.cid;


SELECT * FROM gold.dim_customers;

SELECT DISTINCT gender FROM gold.dim_customers;