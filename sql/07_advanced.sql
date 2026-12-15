USE ecommerce_analytics;

-- A. RFM customer segments
SELECT CASE WHEN f_score >= 3 AND r_score >= 4 THEN 'Loyal'
            WHEN m_score >= 4 AND r_score >= 4 THEN 'Big recent spender'
            WHEN m_score >= 4 AND r_score <= 2 THEN 'At risk'
            WHEN r_score >= 4 THEN 'New / recent'
            ELSE 'Others' END AS segment,
       COUNT(*) AS customers, ROUND(SUM(monetary),2) AS revenue
FROM v_rfm GROUP BY segment ORDER BY revenue DESC;

-- B. Days until a customer's next order (LEAD)
WITH t AS (
  SELECT customer_unique_id, purchased_at,
         LEAD(purchased_at) OVER (PARTITION BY customer_unique_id ORDER BY purchased_at) AS next_at
  FROM v_sales)
SELECT ROUND(AVG(DATEDIFF(next_at, purchased_at)),1) AS avg_days_to_next_order
FROM t WHERE next_at IS NOT NULL;

-- C. Top 3 products in each category (RANK)
WITH p AS (
  SELECT d.category, i.product_id, SUM(i.price) AS revenue,
         RANK() OVER (PARTITION BY d.category ORDER BY SUM(i.price) DESC) AS rnk
  FROM fact_order_items i JOIN v_sales s USING (order_id) JOIN dim_products d USING (product_id)
  GROUP BY d.category, i.product_id)
SELECT * FROM p WHERE rnk <= 3 ORDER BY category, rnk LIMIT 15;

-- D. Payment methods
SELECT payment_type, COUNT(*) AS payments, ROUND(SUM(payment_value),2) AS amount,
       ROUND(AVG(payment_installments),1) AS avg_installments
FROM payments GROUP BY payment_type ORDER BY amount DESC;

-- E. Revenue and late % by state
SELECT customer_state, SUM(order_value) AS revenue,
       ROUND(100*AVG(DATE(delivered_at) > DATE(estimated_at)),1) AS late_pct
FROM v_sales GROUP BY customer_state ORDER BY revenue DESC LIMIT 10;

-- F. Sellers above average revenue (subquery)
WITH s AS (SELECT seller_id, SUM(price) AS revenue FROM fact_order_items
           JOIN v_sales USING (order_id) GROUP BY seller_id)
SELECT COUNT(*) AS sellers_above_average FROM s WHERE revenue > (SELECT AVG(revenue) FROM s);
