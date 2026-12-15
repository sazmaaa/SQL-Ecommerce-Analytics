USE ecommerce_analytics;
SET SESSION cte_max_recursion_depth = 5000;
DROP TABLE IF EXISTS fact_order_items, fact_orders, dim_customers, dim_products, dim_sellers, dim_date;

CREATE TABLE dim_customers AS
SELECT customer_id, customer_unique_id, customer_city, customer_state FROM customers;
ALTER TABLE dim_customers ADD PRIMARY KEY (customer_id);

CREATE TABLE dim_products AS
SELECT p.product_id,
       COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS category,
       p.product_weight_g
FROM products p LEFT JOIN category_translation t USING (product_category_name);
ALTER TABLE dim_products ADD PRIMARY KEY (product_id);

CREATE TABLE dim_sellers AS SELECT seller_id, seller_city, seller_state FROM sellers;
ALTER TABLE dim_sellers ADD PRIMARY KEY (seller_id);

CREATE TABLE dim_date (date_key DATE PRIMARY KEY, year_num INT, quarter_num INT,
  month_num INT, month_name VARCHAR(10), day_name VARCHAR(10));
INSERT INTO dim_date
WITH RECURSIVE d AS (
  SELECT DATE(MIN(order_purchase_timestamp)) AS dt FROM orders
  UNION ALL
  SELECT dt + INTERVAL 1 DAY FROM d
  WHERE dt < (SELECT DATE(MAX(order_purchase_timestamp)) FROM orders))
SELECT dt, YEAR(dt), QUARTER(dt), MONTH(dt), MONTHNAME(dt), DAYNAME(dt) FROM d;

CREATE TABLE fact_orders AS
SELECT o.order_id, o.customer_id, o.order_status,
       CAST(o.order_purchase_timestamp AS DATE) AS date_key,
       o.order_purchase_timestamp AS purchased_at,
       o.order_delivered_customer_date AS delivered_at,
       o.order_estimated_delivery_date AS estimated_at,
       i.order_value, r.review_score
FROM orders o
LEFT JOIN (SELECT order_id, SUM(price + freight_value) AS order_value
           FROM order_items GROUP BY order_id) i USING (order_id)
LEFT JOIN clean_reviews r USING (order_id);
ALTER TABLE fact_orders ADD PRIMARY KEY (order_id), ADD INDEX (customer_id), ADD INDEX (date_key);

CREATE TABLE fact_order_items AS
SELECT order_id, order_item_id, product_id, seller_id, price, freight_value FROM order_items;
ALTER TABLE fact_order_items ADD PRIMARY KEY (order_id, order_item_id),
  ADD INDEX (product_id), ADD INDEX (seller_id);
