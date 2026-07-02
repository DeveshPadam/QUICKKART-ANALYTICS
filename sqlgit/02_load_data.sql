-- =====================================================================
-- QuickKart — load CSVs into MySQL
-- =====================================================================
-- IMPORTANT: This file uses LOAD DATA LOCAL INFILE so the CSVs are read
-- from the *client* machine. Before running, make sure your MySQL client
-- and server both allow local infile:
--
--   Server side  (my.cnf / my.ini):
--       [mysqld]
--       local_infile = 1
--
--   Client side  (when launching mysql):
--       mysql --local-infile=1 -u root -p
--
-- Then edit the file path below to point to YOUR data/ folder
-- and run:
--       mysql --local-infile=1 -u root -p quickkart < 02_load_data.sql
--
-- If LOAD DATA LOCAL INFILE is too painful to enable on your setup,
-- use the Python loader script in /generator/load_to_mysql.py instead.
-- =====================================================================

USE quickkart;

SET FOREIGN_KEY_CHECKS = 0;
SET UNIQUE_CHECKS      = 0;
SET autocommit         = 0;

-- ---------------------------------------------------------------------
-- 1. dark_stores
-- ---------------------------------------------------------------------
LOAD DATA LOCAL INFILE 'PATH_TO_DATA_FOLDER/dark_stores.csv'
INTO TABLE dark_stores
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(store_id, store_code, city, area, latitude, longitude,
 launch_date, monthly_rent_inr, staff_count, store_size_sqft);

-- ---------------------------------------------------------------------
-- 2. customers
-- ---------------------------------------------------------------------
LOAD DATA LOCAL INFILE 'PATH_TO_DATA_FOLDER/customers.csv'
INTO TABLE customers
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(customer_id, signup_date, city, area, age_group, gender,
 acquisition_channel);

-- ---------------------------------------------------------------------
-- 3. riders
-- ---------------------------------------------------------------------
LOAD DATA LOCAL INFILE 'PATH_TO_DATA_FOLDER/riders.csv'
INTO TABLE riders
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(rider_id, store_id, joining_date, vehicle_type,
 base_pay_per_order, status);

-- ---------------------------------------------------------------------
-- 4. products
-- ---------------------------------------------------------------------
LOAD DATA LOCAL INFILE 'PATH_TO_DATA_FOLDER/products.csv'
INTO TABLE products
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(product_id, product_name, category, subcategory, brand,
 mrp, selling_price, cost_price, pack_size, shelf_life_days,
 is_perishable);

-- ---------------------------------------------------------------------
-- 5. weather_log
-- ---------------------------------------------------------------------
LOAD DATA LOCAL INFILE 'PATH_TO_DATA_FOLDER/weather_log.csv'
INTO TABLE weather_log
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(weather_id, city, observation_ts, temperature_c,
 rainfall_mm, weather_condition);

-- ---------------------------------------------------------------------
-- 6. orders
-- ---------------------------------------------------------------------
LOAD DATA LOCAL INFILE 'PATH_TO_DATA_FOLDER/orders.csv'
INTO TABLE orders
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(order_id, customer_id, store_id, order_timestamp, order_status,
 promised_delivery_minutes, subtotal_inr, discount_inr,
 delivery_fee_inr, final_amount_inr, payment_method, @coupon)
SET coupon_code = NULLIF(@coupon, '');

-- ---------------------------------------------------------------------
-- 7. order_items
-- ---------------------------------------------------------------------
LOAD DATA LOCAL INFILE 'PATH_TO_DATA_FOLDER/order_items.csv'
INTO TABLE order_items
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(order_item_id, order_id, product_id, quantity,
 unit_price_inr, item_total_inr);

-- ---------------------------------------------------------------------
-- 8. deliveries
-- ---------------------------------------------------------------------
LOAD DATA LOCAL INFILE 'PATH_TO_DATA_FOLDER/deliveries.csv'
INTO TABLE deliveries
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(delivery_id, order_id, rider_id, pickup_timestamp,
 delivery_timestamp, actual_delivery_minutes, distance_km,
 rider_payout_inr, sla_breached);

COMMIT;
SET FOREIGN_KEY_CHECKS = 1;
SET UNIQUE_CHECKS      = 1;

-- ---------------------------------------------------------------------
-- Quick sanity check after loading
-- ---------------------------------------------------------------------
SELECT 'dark_stores'  AS table_name, COUNT(*) AS rows FROM dark_stores  UNION ALL
SELECT 'customers',    COUNT(*) FROM customers   UNION ALL
SELECT 'riders',       COUNT(*) FROM riders      UNION ALL
SELECT 'products',     COUNT(*) FROM products    UNION ALL
SELECT 'weather_log',  COUNT(*) FROM weather_log UNION ALL
SELECT 'orders',       COUNT(*) FROM orders      UNION ALL
SELECT 'order_items',  COUNT(*) FROM order_items UNION ALL
SELECT 'deliveries',   COUNT(*) FROM deliveries;
