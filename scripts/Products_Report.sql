/*
============================================================================================================
Product Report
============================================================================================================

Purpose:
This report consolidates key product metrics and behaviors.

Highlights:
1. Gathers essential fields such as product name, category, subcategory, and cost.
2. Segments products by revenue to identify High-Performers, Mid-Range, or Low-Performers.
3. Aggregates product-level metrics:
	- total orders
	- total sales
	- total quantity sold
	- total customers (unique)
	- max order date
	- lifespan (in months)
	- avg selling price
4. Calculates valuable KPIs:
	- recency (months since last sale)
	- average order revenue (AOR)
	- average monthly revenue
*/

CREATE OR ALTER VIEW gold.report_products as 

with base_query as(
--1. Base Query : Retrieves core columns from tables

	Select -- Step 3 : Select required columns
	fs.order_number,
	fs.order_date,
	fs.customer_key, -- instead of product_key like in the customers report
	fs.sales_amount,
	fs.quantity,
	p.product_key,
	p.product_name,
	p.category,
	p.subcategory,
	p.cost
	-- Step 4: No Transformations req for this case
	from gold.fact_sales fs -- Step 1 : Main table 'from' DB
	LEFT JOIN gold.dim_products p -- Step 2 : 'Left Join' Facts table with other case specific 'Dimension' tables
	on fs.product_key = p.product_key
	where fs.order_date IS NOT NULL -- Step 3 : Filter out unwanted rows 
)
, product_aggregation as (
	--2) Product Aggregation(based on Base Data): Summarizes key metrics at the customer level

	Select 
	product_key,
	product_name,
	category,
	subcategory,
	cost,
	COUNT(DISTINCT order_number) as total_orders, -- use of order_number
	COUNT(DISTINCT customer_key) as total_customers, -- use of customer_key
	SUM(sales_amount) as total_sales,
	SUM(quantity) as total_quantity,
	MAX(order_date) as last_sale_date,
	datediff(month,min(order_date),max(order_date)) as lifespan,
	ROUND(AVG(CAST(sales_amount as float) / NULLIF(quantity,0)), 2) as avg_selling_price
	from base_query
	group by product_key,
	product_name,
	category,
	subcategory,
	cost

)
--3. Final Query
Select
product_key,
product_name,
category,
subcategory,
cost,
last_sale_date,
DATEDIFF(month, last_sale_date, GETDATE()) as recency, -- KPI : recency
case -- product segment
	when total_salsses > 50000 then 'HIGH PERFORMER'
	when total_sales >= 10000  then 'MID-RANGE'
	else 'LOW-PERFORMER'
end as product_segment,
total_orders, -- aggregations start from here
total_sales,
total_quantity,
total_customers, 
avg_selling_price,
case -- KPI : Avg Order Revenue (AOR)
	when total_orders = 0 then 0
	else ROUND(CAST(total_sales as float)/ total_orders,2) 
end as avg_order_revenue,
lifespan,
case -- KPI : Avg Monthly Revenue
	when lifespan = 0 then total_sales
	else ROUND(CAST(total_sales as float)/ lifespan,2) 
end as avg_monthly_revenue
from product_aggregation


-- Query to see all data from view
Select * from gold.report_products