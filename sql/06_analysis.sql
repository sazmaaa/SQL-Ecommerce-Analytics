USE ecommerce_analytics;

-- Q1 Total revenue
SELECT SUM(order_value) AS total_revenue FROM v_sales;
-- Q2 Orders placed
SELECT COUNT(*) AS total_orders FROM fact_orders;
-- Q3 Average order value
SELECT ROUND(AVG(order_value),2) AS avg_order_value FROM v_sales;
-- Q4 Top categories
SELECT * FROM v_category_revenue ORDER BY revenue DESC LIMIT 10;
-- Q5 Best months
SELECT * FROM v_monthly_revenue ORDER BY revenue DESC LIMIT 5;
-- Q6 Top 10 customers
SELECT customer_unique_id, SUM(order_value) AS spent FROM v_sales
GROUP BY customer_unique_id ORDER BY spent DESC LIMIT 10;
-- Q7 Top sellers
SELECT i.seller_id, SUM(i.price) AS revenue, RANK() OVER (ORDER BY SUM(i.price) DESC) AS seller_rank
FROM fact_order_items i JOIN v_sales s USING (order_id)
GROUP BY i.seller_id ORDER BY seller_rank LIMIT 10;
-- Q8 Repeat customers
WITH c AS (SELECT customer_unique_id, COUNT(*) AS n FROM v_sales GROUP BY customer_unique_id)
SELECT ROUND(100 * AVG(n > 1), 2) AS repeat_customer_pct FROM c;
-- Q9 Most valuable customers (RFM)
SELECT * FROM v_rfm ORDER BY r_score + f_score + m_score DESC, monetary DESC LIMIT 10;
-- Q10 Best selling products
SELECT i.product_id, p.category, COUNT(*) AS units, SUM(i.price) AS revenue
FROM fact_order_items i JOIN v_sales s USING (order_id) JOIN dim_products p USING (product_id)
GROUP BY i.product_id, p.category ORDER BY units DESC LIMIT 10;
-- Q11 Average delivery days
SELECT ROUND(AVG(TIMESTAMPDIFF(HOUR, purchased_at, delivered_at))/24, 1) AS avg_delivery_days FROM v_sales;
-- Q12 Late deliveries
SELECT CASE WHEN delivered_at IS NULL THEN 'unknown'
            WHEN DATE(delivered_at) > DATE(estimated_at) THEN 'late'
            ELSE 'on time' END AS delivery_status, COUNT(*) AS orders
FROM v_sales GROUP BY delivery_status;
-- Q13 Late delivery vs review score
SELECT CASE WHEN DATE(delivered_at) > DATE(estimated_at) THEN 'late' ELSE 'on time' END AS delivery_status,
       ROUND(AVG(review_score),2) AS avg_score, COUNT(review_score) AS reviews
FROM v_sales WHERE delivered_at IS NOT NULL GROUP BY delivery_status;
-- Q14 Monthly revenue, running total, growth
SELECT order_month, revenue,
       SUM(revenue) OVER (ORDER BY order_month) AS running_total,
       ROUND(100*(revenue - LAG(revenue) OVER (ORDER BY order_month))
             / LAG(revenue) OVER (ORDER BY order_month), 1) AS growth_pct
FROM v_monthly_revenue ORDER BY order_month;
-- Q15 Cohort retention
WITH first_buy AS (
  SELECT customer_unique_id, MIN(purchased_at) AS first_at FROM v_sales GROUP BY customer_unique_id),
activity AS (
  SELECT DISTINCT s.customer_unique_id, DATE_FORMAT(f.first_at,'%Y-%m') AS cohort,
         PERIOD_DIFF(DATE_FORMAT(s.purchased_at,'%Y%m'), DATE_FORMAT(f.first_at,'%Y%m')) AS month_no
  FROM v_sales s JOIN first_buy f USING (customer_unique_id)),
counts AS (SELECT cohort, month_no, COUNT(*) AS customers FROM activity GROUP BY cohort, month_no)
SELECT cohort, month_no, customers,
       ROUND(100*customers / FIRST_VALUE(customers) OVER (PARTITION BY cohort ORDER BY month_no), 2) AS retention_pct
FROM counts ORDER BY cohort, month_no;
