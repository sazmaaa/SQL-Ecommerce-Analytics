USE ecommerce_analytics;

-- Missing values
SELECT SUM(order_id IS NULL) AS no_order_id, SUM(order_approved_at IS NULL) AS no_approval,
       SUM(order_delivered_customer_date IS NULL) AS no_delivery_date FROM orders;
SELECT COUNT(*) AS products_without_category FROM products WHERE product_category_name IS NULL;

-- Duplicates
SELECT order_id, COUNT(*) FROM orders GROUP BY order_id HAVING COUNT(*) > 1;

-- Keep the latest review of each order
DROP TABLE IF EXISTS clean_reviews;
CREATE TABLE clean_reviews AS
SELECT review_id, order_id, review_score, review_creation_date FROM (
  SELECT r.*, ROW_NUMBER() OVER (PARTITION BY order_id
         ORDER BY review_answer_timestamp DESC, review_id) AS rn
  FROM reviews r) x
WHERE rn = 1;
ALTER TABLE clean_reviews ADD INDEX (order_id);

-- Invalid records
SELECT CASE WHEN price <= 0 THEN 'bad price' WHEN freight_value < 0 THEN 'bad freight'
            ELSE 'ok' END AS check_result, COUNT(*) FROM order_items GROUP BY check_result;
SELECT COUNT(*) AS zero_payments FROM payments WHERE payment_value <= 0;

-- Wrong date order
SELECT SUM(order_delivered_customer_date < order_purchase_timestamp) AS delivered_before_purchase,
       SUM(order_delivered_customer_date < order_delivered_carrier_date) AS delivered_before_shipping
FROM orders;

-- CAST
SELECT order_id, CAST(order_purchase_timestamp AS DATE) AS purchase_date FROM orders LIMIT 5;

-- Orders with no items
SELECT COUNT(*) AS orders_without_items FROM orders o
LEFT JOIN (SELECT DISTINCT order_id FROM order_items) i USING (order_id) WHERE i.order_id IS NULL;
