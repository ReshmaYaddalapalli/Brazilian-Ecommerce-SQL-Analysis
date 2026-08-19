

  USE [Ecommerce-SQL-Analysis];

/* ==========================================================
   Brazilian E-Commerce SQL Analysis
   Dataset: Brazilian E-Commerce Public Dataset by Olist
   Database: Ecommerce_SQL_Project
   Tool: Microsoft SQL Server
   =========================================================*/


-- ============================================================
-- SECTION 1: REVENUE TREND OVER TIME
-- ============================================================
-- Business Question:
-- How has the company's total revenue changed each year?
-- ============================================================

    SELECT year,
           total_revenue,
           previous_year_revenue,
           CASE WHEN previous_year_revenue IS NULL THEN NULL
                ELSE CAST(total_revenue-previous_year_revenue AS FLOAT)/previous_year_revenue * 100
           END AS revenue_change_percentage
    FROM
    (
    SELECT YEAR(o.order_purchase_timestamp) AS year,
           SUM(payment_value) AS total_revenue,
           LAG(SUM(payment_value)) OVER(ORDER BY YEAR(o.order_purchase_timestamp)) AS previous_year_revenue
    FROM orders o
    JOIN order_payments op
         ON o.order_id=op.order_id
    GROUP BY YEAR(o.order_purchase_timestamp)
    )T;

-- ============================================================
-- SECTION 2: CUSTOMER GROWTH OVER TIME
-- ============================================================
-- Business Question:
-- How has the number of unique customers changed each year?
-- ============================================================
    
    SELECT year,
           unique_customers,
           previous_year_customers,
           CASE WHEN previous_year_customers IS NULL THEN NULL
                ELSE CAST(unique_customers-previous_year_customers AS FLOAT)/previous_year_customers *100
           END AS customer_growth_percentage 
    FROM
    (
    SELECT YEAR(o.order_purchase_timestamp) year,
           COUNT(DISTINCT c.customer_unique_id) AS unique_customers,
           LAG(COUNT(DISTINCT c.customer_unique_id)) OVER(ORDER BY  YEAR(o.order_purchase_timestamp)) AS previous_year_customers
    FROM customers c
    JOIN orders o
         ON c.customer_id=o.customer_id
    GROUP BY YEAR(o.order_purchase_timestamp)
    )T;

-- ============================================================
-- SECTION 3: ORDER GROWTH
-- ============================================================
-- Business Question:
-- How has the number of orders changed each year?
-- ============================================================

    SELECT year,
           total_orders,
           previous_year_orders,
            CASE WHEN previous_year_orders IS NULL THEN NULL
                 ELSE CAST(total_orders-previous_year_orders AS FLOAT)/previous_year_orders *100
                 END AS order_growth_percentage, 
           DENSE_RANK() OVER (ORDER BY total_orders DESC) AS order_volume_rank
     FROM
     (
     SELECT YEAR(order_purchase_timestamp) year,
            COUNT(order_id) AS total_orders,
            LAG(COUNT(order_id)) OVER(ORDER BY YEAR(order_purchase_timestamp)) AS previous_year_orders
     FROM orders     
     GROUP BY YEAR(order_purchase_timestamp)
     )T
     ORDER BY order_volume_rank;

-- ============================================================
-- SECTION 4: ORDER STATUS PERFORMANCE
-- ============================================================
-- Business Question:
-- What percentage of orders fall into each order status?
-- ============================================================
    WITH status_orders AS
    (
    SELECT order_status,
           COUNT(DISTINCT order_id) orders_count
    FROM orders
    GROUP BY order_status
    ),
    overall_orders AS
    (
    SELECT COUNT(order_id) AS total_orders_count
    FROM orders
    )
    SELECT s.order_status AS order_status,
           s.orders_count as total_orders,
           CAST(s.orders_count AS FLOAT)/o.total_orders_count * 100 AS percentage_of_orders,
           DENSE_RANK() OVER(ORDER BY CAST(s.orders_count AS FLOAT)/o.total_orders_count * 100 DESC) AS Ranking
    FROM status_orders s
    CROSS JOIN overall_orders o
    ORDER BY Ranking;

-- ============================================================
-- SECTION 5: REPEAT CUSTOMER BEHAVIOR
-- ============================================================
-- Business Question:
-- What percentage of customers are repeat customers, and
-- what percentage of total revenue comes from repeat customers?
-- ============================================================

    WITH customer_orders AS
    (
    SELECT c.customer_unique_id,
           COUNT(o.order_id) AS total_orders
    FROM customers c
    JOIN orders o
         ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
    ),
    repeat_customers AS
    (
    SELECT customer_unique_id
    FROM customer_orders
    WHERE total_orders > 1
    ),
    repeat_customer_revenue AS
    (
    SELECT SUM(p.payment_value) AS repeat_revenue
    FROM repeat_customers r
    JOIN customers c
         ON r.customer_unique_id = c.customer_unique_id
    JOIN orders o
         ON c.customer_id = o.customer_id
    JOIN order_payments p
         ON o.order_id = p.order_id
    )
    SELECT
         COUNT(*) AS total_unique_customers,
         (SELECT COUNT(*) FROM repeat_customers) AS repeat_customers,
         CAST((SELECT COUNT(*) FROM repeat_customers) AS FLOAT) / COUNT(*) * 100 AS repeat_customer_percentage,
         rcr.repeat_revenue AS repeat_customer_revenue,
         CAST(rcr.repeat_revenue AS FLOAT)/ (SELECT SUM(payment_value) FROM order_payments) * 100 AS repeat_revenue_percentage     
   FROM customer_orders
   CROSS JOIN repeat_customer_revenue rcr;

-- ============================================================
-- SECTION 6: CUSTOMER VALUE BY STATE
-- ============================================================
-- Business Question:
-- Which customer states generate the highest average
-- revenue per customer?
-- ============================================================

   WITH state_revenue AS
   (
   SELECT c.customer_state,
          SUM(p.payment_value) AS total_revenue
   FROM customers c                                                
   JOIN orders o
        ON c.customer_id=o.customer_id
   JOIN order_payments p
        ON o.order_id=p.order_id
   GROUP BY c.customer_state
   ),
   state_customers AS
   (
   SELECT customer_state,
          COUNT(DISTINCT customer_unique_id) AS unique_customers
   FROM customers
   GROUP BY customer_state
   )
   SELECT sr.customer_state AS customer_state,
          sr.total_revenue AS total_revenue,
          sc.unique_customers AS unique_customers,
          CAST(sr.total_revenue AS FLOAT)/sc.unique_customers AS average_revenue_per_customer
   FROM state_revenue sr
   JOIN state_customers sc
        ON sr.customer_state=sc.customer_state

-- ============================================================
-- SECTION 7: PRODUCT CATEGORY REVENUE
-- ============================================================
-- Business Question:
-- Which top 10 product categories generate the highest total revenue?
-- ============================================================

    SELECT TOP 10 
           pt.[column2] AS product_category,
           SUM(ot.price) AS total_revenue
    FROM products p
    JOIN order_items ot
         ON p.product_id=ot.product_id
    JOIN product_category_name_translation pt
         ON p.product_category_name=pt.[column1]
    GROUP BY pt.[column2]
    ORDER BY total_revenue DESC;

-- SECTION 8: PRODUCT CATEGORY PERFORMANCE
-- ============================================================
-- Business Question:
-- Which top 10 product categories have the most unique products
-- and the highest number of orders?
-- ============================================================

    SELECT TOP 10
           pt.[column2] AS product_category,
           COUNT(DISTINCT p.product_id) AS unique_products,
           COUNT(DISTINCT ot.order_id) AS unique_orders
    FROM products p
    JOIN order_items ot
         ON p.product_id=ot.product_id
    JOIN product_category_name_translation pt
         ON p.product_category_name=pt.[column1]
    GROUP BY pt.[column2]
    ORDER BY unique_products DESC,
           unique_orders DESC;

-- ============================================================
-- SECTION 9: SELLER PERFORMANCE
-- ============================================================
-- Business Question:
-- Which sellers generate the highest total revenue and
-- how many unique orders do they have?
-- ============================================================
 
     SELECT TOP 10
            seller_id,
            SUM(price) total_revenue,
            COUNT(DISTINCT order_id) AS unique_orders
     FROM order_items
     GROUP BY seller_id
     ORDER BY total_revenue DESC;

-- ============================================================
-- SECTION 10: SELLER REVENUE AND CUSTOMER REVIEWS
-- ============================================================
-- Business Question:
-- Which sellers generate the highest revenue while also
-- maintaining a strong average customer review score?
-- ============================================================
    
   WITH seller_revenue AS
   (
   SELECT seller_id,
          SUM(price) AS total_revenue,
          COUNT(DISTINCT order_id) AS unique_orders
   FROM order_items 
   GROUP BY seller_id
   ),
   seller_review AS
   (
   SELECT
        oi.seller_id,
        AVG(r.review_score) AS average_review_score
    FROM order_items oi
    JOIN order_reviews r
        ON oi.order_id = r.order_id
    GROUP BY oi.seller_id
    )
    SELECT TOP 10
       sr.seller_id,
       sr.total_revenue,
       sr.unique_orders,
       rv.average_review_score
   FROM seller_revenue sr
   JOIN seller_review rv
       ON sr.seller_id = rv.seller_id
   WHERE rv.average_review_score >= 4
   ORDER BY sr.total_revenue DESC;

-- ============================================================
-- SECTION 11: DELIVERY PERFORMANCE
-- ============================================================
-- Business Question:
-- Which customer states have the highest average delivery time,
-- and how many orders were delivered there?
-- ============================================================

    SELECT TOP 10
           c.customer_state,
           AVG(DATEDIFF(day,o.order_purchase_timestamp,o.order_delivered_customer_date)) AS average_delivery_time,
           COUNT(DISTINCT order_id) AS total_delivered_orders
    FROM customers c
    JOIN orders o
         ON c.customer_id=o.customer_id
    WHERE o.order_delivered_customer_date IS NOT NULL
    GROUP BY c.customer_state
    ORDER BY average_delivery_time DESC;

-- ============================================================
-- SECTION 12: PAYMENT METHOD PERFORMANCE
-- ============================================================
-- Business Question:
-- Which payment methods generate the most revenue,
-- and what is the average payment value for each method?
-- ============================================================

    SELECT TOP 10
           payment_type,
           SUM(payment_value) AS total_revenue,
           COUNT(DISTINCT order_id) AS unique_orders,
           AVG(payment_value) AS average_payment_value 
    FROM order_payments
    GROUP BY payment_type
    ORDER BY total_revenue DESC;

-- ============================================================
-- SECTION 13: CUSTOMER REVIEW PERFORMANCE
-- ============================================================
-- Business Question:
-- How are customer reviews distributed across the different
-- review scores, and what percentage of reviews does each
-- score represent?
-- ============================================================

    WITH reviews_per_score AS
    (
    SELECT review_score,
           COUNT(*) AS total_reviews
    FROM order_reviews
    GROUP BY review_score
    ),
    total_reviews AS
    (
    SELECT SUM(total_reviews) AS overall_reviews
    FROM reviews_per_score
    )
    SELECT r.review_score,
           r.total_reviews,
           CAST(r.total_reviews AS FLOAT) / t.overall_reviews * 100 AS review_percentage
    FROM reviews_per_score r
    CROSS JOIN total_reviews t
    ORDER BY r.review_score;

-- ============================================================
-- SECTION 14: ORDER CANCELLATION ANALYSIS
-- ============================================================
-- Business Question:
-- What percentage of orders were canceled, and how has
-- the cancellation rate changed by year?
-- ============================================================

    SELECT year,
           total_orders,
           canceled_orders,
           CAST(canceled_orders AS FLOAT)/total_orders *100 AS cancellation_percentage
    FROM
    (
    SELECT YEAR(order_purchase_timestamp) year,
           COUNT(DISTINCT order_id) AS total_orders,
           COUNT(CASE WHEN order_status='canceled' THEN order_id
                 END) AS canceled_orders          
    FROM ORDERS
    GROUP BY YEAR(order_purchase_timestamp)
    )T
    
-- ============================================================
-- SECTION 15: CUSTOMER REVENUE ANALYSIS
-- ============================================================
-- Business Question:
-- Do repeat customers generate more average revenue per
-- customer than one-time customers?
-- ============================================================
    
    WITH customer_orders AS
   (
    SELECT c.customer_unique_id,
           COUNT(DISTINCT o.order_id) AS total_orders
    FROM customers c
    JOIN orders o
         ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
  ),
  customer_revenue AS
  (
    SELECT co.customer_unique_id,
           co.total_orders,
           SUM(op.payment_value) AS total_revenue
    FROM customer_orders co
    JOIN customers c
         ON co.customer_unique_id = c.customer_unique_id
    JOIN orders o
         ON c.customer_id = o.customer_id
    JOIN order_payments op
         ON o.order_id = op.order_id
    GROUP BY co.customer_unique_id,
             co.total_orders
  ),
  customer_type AS
  (
    SELECT customer_unique_id,
           total_orders,
           total_revenue,
           CASE
               WHEN total_orders > 1 THEN 'Repeat Customer'
               ELSE 'One-Time Customer'
           END AS customer_type
    FROM customer_revenue
  )
   SELECT customer_type,
       COUNT(*) AS customers,
       AVG(total_revenue) AS average_customer_revenue
   FROM customer_type
   GROUP BY customer_type;
    
   



   



    


     
