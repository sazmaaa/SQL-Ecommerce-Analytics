DROP DATABASE IF EXISTS ecommerce_analytics;
CREATE DATABASE ecommerce_analytics CHARACTER SET utf8mb4;
USE ecommerce_analytics;

CREATE TABLE customers (customer_id CHAR(32), customer_unique_id CHAR(32),
  customer_zip_code_prefix CHAR(5), customer_city VARCHAR(100), customer_state CHAR(2));
CREATE TABLE orders (order_id CHAR(32), customer_id CHAR(32), order_status VARCHAR(20),
  order_purchase_timestamp DATETIME, order_approved_at DATETIME,
  order_delivered_carrier_date DATETIME, order_delivered_customer_date DATETIME,
  order_estimated_delivery_date DATETIME);
CREATE TABLE order_items (order_id CHAR(32), order_item_id INT, product_id CHAR(32),
  seller_id CHAR(32), shipping_limit_date DATETIME, price DECIMAL(10,2), freight_value DECIMAL(10,2));
CREATE TABLE payments (order_id CHAR(32), payment_sequential INT, payment_type VARCHAR(30),
  payment_installments INT, payment_value DECIMAL(10,2));
CREATE TABLE products (product_id CHAR(32), product_category_name VARCHAR(100),
  product_name_length INT, product_description_length INT, product_photos_qty INT,
  product_weight_g INT, product_length_cm INT, product_height_cm INT, product_width_cm INT);
CREATE TABLE sellers (seller_id CHAR(32), seller_zip_code_prefix CHAR(5),
  seller_city VARCHAR(100), seller_state CHAR(2));
CREATE TABLE reviews (review_id CHAR(32), order_id CHAR(32), review_score INT,
  review_comment_title TEXT, review_comment_message TEXT,
  review_creation_date DATETIME, review_answer_timestamp DATETIME);
CREATE TABLE geolocation (zip_code_prefix CHAR(5), lat DECIMAL(17,14), lng DECIMAL(17,14),
  city VARCHAR(100), state CHAR(2));
CREATE TABLE category_translation (product_category_name VARCHAR(100),
  product_category_name_english VARCHAR(100));
