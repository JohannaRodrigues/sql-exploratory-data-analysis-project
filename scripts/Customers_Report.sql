/*
=================================================================
Customer Report
=================================================================
Purpose:
This report consolidates key customer metrics and behaviors
Highlights:
1. Gathers essential fields such as names, ages, and transaction details.
2. Segments customers into categories (VIP, Regular, New) and age groups.
3. Aggregates customer-level metrics:
	- total orders
	- total sales
	- total quantity purchased
	- total products
	- max order date
	- lifespan (in months)
4. Calculates valuable KPIs:
	- recency (months since last order)
	- average order value
	- average monthly spend
*/

CREATE OR ALTER VIEW gold.report_customers as 

with base_query as(
--1. Base Query : Retrieves core columns from tables

	Select -- Step 3 : Select required columns
	fs.order_number,
	fs.product_key,
	fs.order_date,
	fs.sales_amount,
	fs.quantity,
	c.customer_key,
	c.customer_number,
	concat (c.first_name,' ',c.last_name) as customer_name, -- Step 4: Tranformations like formatting columns or deriving new cols
	DATEDIFF(year,c.birthdate,GETDATE()) as customer_age-- Step 4: Tranformations like formatting columns or deriving new cols
	from gold.fact_sales fs -- Step 1 : Main table 'from' DB
	LEFT JOIN gold.dim_customers c -- Step 2 : 'Left Join' Facts table with other case specific 'Dimension' tables
	on fs.customer_key = c.customer_key
	where fs.order_date IS NOT NULL -- Step 3 : Filter out unwanted rows 
)
, customer_aggregation as (
	--2) Customer Aggregation(based on Base Data): Summarizes key metrics at the customer level

	Select 
	customer_key,
	customer_number,
	customer_name,
	customer_age,
	COUNT(DISTINCT order_number) as total_orders, -- use of order_number
	SUM(sales_amount) as total_sales,
	SUM(quantity) as total_quantity,
	COUNT(DISTINCT product_key) as total_products, -- use of product_key
	MAX(order_date) as last_order_date,
	datediff(month,min(order_date),max(order_date)) as customer_lifespan
	from base_query
	group by customer_key,
	customer_number,
	customer_name,
	customer_age

)


--3. Final Query
Select
customer_key,
customer_number,
customer_name,
customer_age,
case -- age group
	when customer_age < 20 then 'Under 20'
	when customer_age between 20 and 29 then '20-29'
	when customer_age between 30 and 39 then '30-39'
	when customer_age between 40 and 49 then '40-49'
	else '50 and above'
end as age_group,
case -- customer segment
	when total_sales > 5000 and customer_lifespan >=12 then 'VIP'
	when total_sales <=5000 and customer_lifespan >=12 then 'Regular'
	else 'New'
end as customer_segment,
last_order_date,
DATEDIFF(month, last_order_date, GETDATE()) as recency, -- KPI : Recency
total_orders, -- aggregations start from here
total_sales,
total_quantity,
total_products, 
case -- KPI: AOV
	when total_orders = 0 then 0
	else ROUND(CAST(total_sales as float)/ total_orders,2) 
end as avg_order_value,
customer_lifespan,
case -- KPI: Avg Monthly Spend
	when customer_lifespan = 0 then total_sales
	else ROUND(CAST(total_sales as float)/ customer_lifespan,2) 
end as avg_monthly_spend
from customer_aggregation

GO

-- Query to see all data from view
Select * from gold.report_customers

--Query for insights
Select
age_group,
count(customer_number) as total_customers,
sum(total_sales) as total_sales
from gold.report_customers
group by age_group

