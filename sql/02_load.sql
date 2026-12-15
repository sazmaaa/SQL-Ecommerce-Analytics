USE ecommerce_analytics;

LOAD DATA LOCAL INFILE 'data/customers.csv' INTO TABLE customers CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '' LINES TERMINATED BY '\n' IGNORE 1 LINES
(@a,@b,@c,@d,@e)
SET customer_id=NULLIF(@a,''), customer_unique_id=NULLIF(@b,''), customer_zip_code_prefix=NULLIF(@c,''),
    customer_city=NULLIF(@d,''), customer_state=NULLIF(@e,'');

LOAD DATA LOCAL INFILE 'data/orders.csv' INTO TABLE orders CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '' LINES TERMINATED BY '\n' IGNORE 1 LINES
(@a,@b,@c,@d,@e,@f,@g,@h)
SET order_id=NULLIF(@a,''), customer_id=NULLIF(@b,''), order_status=NULLIF(@c,''),
    order_purchase_timestamp=NULLIF(@d,''), order_approved_at=NULLIF(@e,''),
    order_delivered_carrier_date=NULLIF(@f,''), order_delivered_customer_date=NULLIF(@g,''),
    order_estimated_delivery_date=NULLIF(@h,'');

LOAD DATA LOCAL INFILE 'data/order_items.csv' INTO TABLE order_items CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '' LINES TERMINATED BY '\n' IGNORE 1 LINES
(@a,@b,@c,@d,@e,@f,@g)
SET order_id=NULLIF(@a,''), order_item_id=NULLIF(@b,''), product_id=NULLIF(@c,''), seller_id=NULLIF(@d,''),
    shipping_limit_date=NULLIF(@e,''), price=NULLIF(@f,''), freight_value=NULLIF(@g,'');

LOAD DATA LOCAL INFILE 'data/payments.csv' INTO TABLE payments CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '' LINES TERMINATED BY '\n' IGNORE 1 LINES
(@a,@b,@c,@d,@e)
SET order_id=NULLIF(@a,''), payment_sequential=NULLIF(@b,''), payment_type=NULLIF(@c,''),
    payment_installments=NULLIF(@d,''), payment_value=NULLIF(@e,'');

LOAD DATA LOCAL INFILE 'data/products.csv' INTO TABLE products CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '' LINES TERMINATED BY '\n' IGNORE 1 LINES
(@a,@b,@c,@d,@e,@f,@g,@h,@i)
SET product_id=NULLIF(@a,''), product_category_name=NULLIF(@b,''), product_name_length=NULLIF(@c,''),
    product_description_length=NULLIF(@d,''), product_photos_qty=NULLIF(@e,''), product_weight_g=NULLIF(@f,''),
    product_length_cm=NULLIF(@g,''), product_height_cm=NULLIF(@h,''), product_width_cm=NULLIF(@i,'');

LOAD DATA LOCAL INFILE 'data/sellers.csv' INTO TABLE sellers CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '' LINES TERMINATED BY '\n' IGNORE 1 LINES
(@a,@b,@c,@d)
SET seller_id=NULLIF(@a,''), seller_zip_code_prefix=NULLIF(@b,''), seller_city=NULLIF(@c,''), seller_state=NULLIF(@d,'');

LOAD DATA LOCAL INFILE 'data/reviews.csv' INTO TABLE reviews CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '' LINES TERMINATED BY '\r\n' IGNORE 1 LINES
(@a,@b,@c,@d,@e,@f,@g)
SET review_id=NULLIF(@a,''), order_id=NULLIF(@b,''), review_score=NULLIF(@c,''), review_comment_title=NULLIF(@d,''),
    review_comment_message=NULLIF(@e,''), review_creation_date=NULLIF(@f,''), review_answer_timestamp=NULLIF(@g,'');

LOAD DATA LOCAL INFILE 'data/geolocation.csv' INTO TABLE geolocation CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '' LINES TERMINATED BY '\n' IGNORE 1 LINES
(@a,@b,@c,@d,@e)
SET zip_code_prefix=NULLIF(@a,''), lat=NULLIF(@b,''), lng=NULLIF(@c,''), city=NULLIF(@d,''), state=NULLIF(@e,'');

LOAD DATA LOCAL INFILE 'data/category_translation.csv' INTO TABLE category_translation CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '' LINES TERMINATED BY '\r\n' IGNORE 1 LINES
(@a,@b)
SET product_category_name=NULLIF(@a,''), product_category_name_english=NULLIF(@b,'');
