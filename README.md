# Project Overview

This project applies SQL-based exploratory data analysis to a sales data warehouse built using the **Gold layer of the Medallion Architecture**. It focuses on understanding business metrics, identifying trends, evaluating customer and product performance, and deriving analytical insights from sales data.

## Objectives

- Explore database structures, dimensions, and date ranges.
- Calculate key business metrics such as sales, quantity, orders, customers, and average price.
- Analyse sales performance across customers, products, categories, and time periods.
- Identify top-performing and low-performing products and customers.
- Examine cumulative performance, year-over-year changes, and category contributions.
- Segment customers and products using defined business rules.
- Create consolidated customer and product reports.

## Analysis Covered

| Analysis | Purpose |
|---|---|
| Database Exploration | Inspect database tables, schemas, columns, and metadata |
| Dimensions Exploration | Explore customer countries and product categories |
| Date Range Exploration | Identify sales history and customer age ranges |
| Measures Exploration | Calculate key business metrics |
| Magnitude Analysis | Compare metrics across business dimensions |
| Ranking Analysis | Identify top and bottom performers |
| Change Over Time | Analyse monthly sales, customers, and quantities |
| Cumulative Analysis | Calculate running sales totals and average prices |
| Performance Analysis | Compare product sales with averages and previous-year performance |
| Part-to-Whole Analysis | Measure category contribution to overall sales |
| Data Segmentation | Group products by cost and customers by spending and history |

## Customer & Product Reports

The project also includes SQL views designed to consolidate analytical metrics.

### Customer Report

- Customer age and age group
- Customer segments: VIP, Regular, and New
- Total orders, sales, quantity, and products purchased
- Customer lifespan, recency, average order value, and average monthly spend

### Product Report

- Product category, subcategory, and cost
- Product performance segments
- Total orders, sales, quantity, and unique customers
- Product lifespan, recency, average selling price, average order revenue, and average monthly revenue

## SQL Concepts Used

- Aggregate functions: `SUM()`, `COUNT()`, `AVG()`
- Joins and grouping
- Common Table Expressions (CTEs)
- Window functions: `RANK()`, `LAG()`, `SUM() OVER()`, `AVG() OVER()`
- Date functions and date-based aggregation
- `CASE` expressions for segmentation
- Subqueries and derived tables
- Views for reusable reporting queries
