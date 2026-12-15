USE ecommerce_analytics;

CREATE OR REPLACE VIEW v_sales AS
SELECT f.*, c.customer_unique_id, c.customer_state
FROM fact_orders f JOIN dim_customers c USING (customer_id)
WHERE f.order_status = 'delivered';

CREATE OR REPLACE VIEW v_monthly_revenue AS
SELECT DATE_FORMAT(date_key, '%Y-%m') AS order_month, COUNT(*) AS orders, SUM(order_value) AS revenue
FROM v_sales GROUP BY order_month;

CREATE OR REPLACE VIEW v_category_revenue AS
SELECT p.category, COUNT(*) AS items_sold, SUM(i.price) AS revenue
FROM fact_order_items i JOIN v_sales s USING (order_id) JOIN dim_products p USING (product_id)
GROUP BY p.category;

CREATE OR REPLACE VIEW v_rfm AS
WITH base AS (
  SELECT customer_unique_id,
         DATEDIFF((SELECT MAX(purchased_at) FROM v_sales), MAX(purchased_at)) AS recency_days,
         COUNT(*) AS frequency, SUM(order_value) AS monetary
  FROM v_sales GROUP BY customer_unique_id)
SELECT base.*,
       NTILE(5) OVER (ORDER BY recency_days DESC) AS r_score,
       CASE WHEN frequency >= 3 THEN 5 WHEN frequency = 2 THEN 3 ELSE 1 END AS f_score,
       NTILE(5) OVER (ORDER BY monetary) AS m_score
FROM base;
