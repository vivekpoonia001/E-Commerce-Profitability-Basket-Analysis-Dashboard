# E-Commerce Profitability & Basket Analysis

A PostgreSQL + Power BI project analyzing 51,290 e-commerce order records to identify the biggest drivers of profit, evaluate customer segment performance, and flag underperforming product lines.

## Overview
- **51,290 order records** analyzed from the Global Superstore dataset
- Built a normalized 3-table data model (orders, customers, products) using SQL — JOINs, CTEs, and window functions to compute rankings and profit shares
- Identified the **top 3 revenue-driving sub-categories — Copiers, Phones, and Bookcases — which together contribute 42.4% of total profit**
- Found that **"Tables" is the only sub-category operating at a net loss** (-$72,115), despite having some of the highest sales volume, pointing to a discounting/margin issue worth flagging to stakeholders
- Built an interactive Power BI dashboard with drill-down views by category, sub-category, and customer segment, plus a full filter panel (category, segment, region, date range)

## Dataset
Source: [Global Superstore Dataset — Kaggle](https://www.kaggle.com/datasets/apoorvaappz/global-super-store-dataset)

The dataset is not included directly in this repo — download it from the Kaggle link above and follow the SQL scripts to load it into your own PostgreSQL instance.

| Column | Description |
|---|---|
| Order ID / Order Date / Ship Date | Order identifiers and timing |
| Customer ID / Customer Name / Segment | Customer info — Consumer, Corporate, or Home Office |
| Category / Sub-Category / Product Name | Product hierarchy |
| Sales / Quantity / Discount / Profit | Core financial metrics |
| Region / Country / Market | Geographic dimensions |

## Tools used
- **PostgreSQL** (via pgAdmin) — data cleaning, table modeling, SQL analysis
- **Power BI Desktop** — live connection to PostgreSQL, DAX measures, dashboard visuals
- **Kaggle** — data source

## Data model
Built as a star schema, not a single flat table:
- `orders` — fact table (51,290 rows)
- `customers` — dimension table, deduplicated (10,768 unique customers)
- `products` — dimension table, deduplicated (1,590 unique products)

Relationships: `orders.customer_id → customers.customer_id`, `orders.product_id → products.product_id` (both Many-to-One)

## SQL techniques used
- **CTEs** to stage intermediate aggregations
- **Window functions** (`RANK() OVER`, `SUM() OVER (PARTITION BY...)`) to rank sub-categories and customers, and calculate percentage-of-total figures
- **JOINs** across the orders/customers/products star schema
- **Aggregations** (`SUM`, `COUNT`, `AVG`) for profit, sales, and order-count breakdowns

Full queries in [`ecommerce_sql_queries.sql`](ecommerce_sql_queries.sql).

## DAX measures
All Power BI measures documented in [`ecommerce_dax_measures.txt`](ecommerce_dax_measures.txt).

## Dashboard
Includes:
- 4 KPI cards: Total Sales, Total Profit, Total Orders, Profit Margin
- Clustered column chart: Profit by Sub-Category (Tables highlighted red as the sole loss-maker)
- Donut chart: Profit by Customer Segment
- Drill-down Matrix: Category → Sub-Category, with Sales/Profit/Orders
- Filter panel: Category, Segment, Region, and Order Date range slicers

*(Add a dashboard screenshot here.)*

## Key insights
1. **Product concentration**: Just 3 out of 17 sub-categories (Copiers, Phones, Bookcases) generate 42.4% of all profit — the business is heavily reliant on a narrow product range
2. **Consumer segment dominance**: Consumer customers drive the most total profit ($749K, 51% of all profit), but Home Office customers are the most profitable *per order* ($29.65 avg vs $28.25 for Consumer)
3. **Hidden loss-maker**: Tables generates the 2nd-highest sales of any sub-category ($836K) but is the only one losing money overall — a strong candidate for discount policy review

## How to reproduce
1. Download the dataset from the Kaggle link above
2. Run the table creation + import commands from `ecommerce_sql_queries.sql` in PostgreSQL
3. Run the analysis queries to verify the results
4. Open Power BI Desktop → connect live to your PostgreSQL `ecommerce_analysis` database → recreate the DAX measures listed in `ecommerce_dax_measures.txt`

## License
Dataset license belongs to the original Kaggle dataset source. This repository contains only original analysis, SQL queries, DAX formulas, and dashboard design.
