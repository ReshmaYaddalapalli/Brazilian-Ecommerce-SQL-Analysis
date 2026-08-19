# Brazilian E-Commerce SQL Analysis

## Project Overview

This project analyzes the Brazilian E-Commerce Public Dataset by Olist using Microsoft SQL Server.

The goal is to use SQL to explore customer behavior, sales performance, product categories, seller performance, payments, reviews, delivery performance, and order trends.

## Tools Used

- Microsoft SQL Server
- SQL Server Management Studio (SSMS)
- GitHub
- SQL

## Dataset

Brazilian E-Commerce Public Dataset by Olist.

The dataset contains information about customers, orders, payments, products, sellers, reviews, and other aspects of an e-commerce business.

## Business Questions

This project answers 15 business questions, including:

1. How has total revenue changed each year?
2. How has the number of unique customers changed each year?
3. How has the number of orders changed each year?
4. What percentage of orders fall into each order status?
5. What percentage of customers are repeat customers, and how much revenue comes from them?
6. Which customer states generate the highest average revenue per customer?
7. Which product categories generate the highest total revenue?
8. Which product categories have the most unique products and orders?
9. Which sellers generate the highest total revenue?
10. Which sellers generate high revenue while maintaining strong customer reviews?
11. Which customer states have the highest average delivery time?
12. Which payment methods generate the most revenue?
13. How are customer reviews distributed across review scores?
14. What percentage of orders were canceled by year?
15. Do repeat customers generate more average revenue per customer than one-time customers?

## SQL Skills Demonstrated

- SELECT
- WHERE
- GROUP BY
- ORDER BY
- JOIN
- LEFT JOIN
- COUNT
- COUNT(DISTINCT)
- SUM
- AVG
- CASE statements
- CTEs
- CROSS JOIN
- Window functions
- LAG()
- DENSE_RANK()
- DATEDIFF()
- YEAR()
- Percentage calculations
- Customer segmentation
- Aggregation and business analysis

## Revenue Definition

Revenue is defined differently depending on the analysis.

For overall payment-based revenue analysis, `payment_value` from the `order_payments` table is used.

For product category and seller analysis, product `price` from the `order_items` table is used.

## Project Structure

```text
Brazilian-Ecommerce-SQL-Analysis/
│
├── README.md
└── 01_Business_analysis.sql
