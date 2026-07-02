-- =====================================================================
-- QuickKart Analytics — MySQL Schema
-- Industry-grade dark-store analytics for a 10-minute delivery company
-- Author: Devesh
-- =====================================================================
-- This schema models the operational backbone of a quick-commerce
-- company: customers, dark stores, riders, SKUs, orders, the items
-- inside each order, the delivery event for each order, and an
-- hourly weather log per city (used to analyse SLA breaches under rain).
-- =====================================================================

DROP DATABASE IF EXISTS quickkart;
CREATE DATABASE quickkart
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;
USE quickkart;


-- ---------------------------------------------------------------------
-- 1. dark_stores  -- one row per fulfilment centre
-- ---------------------------------------------------------------------
CREATE TABLE dark_stores (
    store_id           INT            PRIMARY KEY,
    store_code         VARCHAR(20)    NOT NULL UNIQUE,
    city               VARCHAR(50)    NOT NULL,
    area               VARCHAR(100)   NOT NULL,
    latitude           DECIMAL(9,6),
    longitude          DECIMAL(9,6),
    launch_date        DATE           NOT NULL,
    monthly_rent_inr   DECIMAL(10,2)  NOT NULL,
    staff_count        INT            NOT NULL,
    store_size_sqft    INT            NOT NULL,
    INDEX idx_store_city (city)
) ENGINE=InnoDB;


-- ---------------------------------------------------------------------
-- 2. customers  -- one row per registered user
-- ---------------------------------------------------------------------
CREATE TABLE customers (
    customer_id          INT          PRIMARY KEY,
    signup_date          DATE         NOT NULL,
    city                 VARCHAR(50)  NOT NULL,
    area                 VARCHAR(100) NOT NULL,
    age_group            VARCHAR(10)  NOT NULL,    -- 18-24, 25-34, 35-44, 45-54, 55+
    gender               VARCHAR(10)  NOT NULL,
    acquisition_channel  VARCHAR(30)  NOT NULL,    -- organic, paid_social, referral, app_store, sms
    INDEX idx_cust_city (city),
    INDEX idx_cust_signup (signup_date)
) ENGINE=InnoDB;


-- ---------------------------------------------------------------------
-- 3. riders  -- delivery executives, attached to a home store
-- ---------------------------------------------------------------------
CREATE TABLE riders (
    rider_id              INT           PRIMARY KEY,
    store_id              INT           NOT NULL,
    joining_date          DATE          NOT NULL,
    vehicle_type          VARCHAR(20)   NOT NULL,   -- bike, ev_bike, cycle
    base_pay_per_order    DECIMAL(6,2)  NOT NULL,
    status                VARCHAR(20)   NOT NULL,   -- active, inactive
    INDEX idx_rider_store (store_id),
    CONSTRAINT fk_rider_store
      FOREIGN KEY (store_id) REFERENCES dark_stores(store_id)
) ENGINE=InnoDB;


-- ---------------------------------------------------------------------
-- 4. products  -- the SKU catalogue
-- ---------------------------------------------------------------------
CREATE TABLE products (
    product_id        INT            PRIMARY KEY,
    product_name      VARCHAR(150)   NOT NULL,
    category          VARCHAR(50)    NOT NULL,
    subcategory       VARCHAR(50)    NOT NULL,
    brand             VARCHAR(80)    NOT NULL,
    mrp               DECIMAL(8,2)   NOT NULL,
    selling_price     DECIMAL(8,2)   NOT NULL,
    cost_price        DECIMAL(8,2)   NOT NULL,
    pack_size         VARCHAR(40)    NOT NULL,
    shelf_life_days   INT            NOT NULL,
    is_perishable     TINYINT(1)     NOT NULL DEFAULT 0,
    INDEX idx_prod_category (category),
    INDEX idx_prod_brand (brand)
) ENGINE=InnoDB;


-- ---------------------------------------------------------------------
-- 5. orders  -- the header for each order
-- ---------------------------------------------------------------------
CREATE TABLE orders (
    order_id                    BIGINT         PRIMARY KEY,
    customer_id                 INT            NOT NULL,
    store_id                    INT            NOT NULL,
    order_timestamp             DATETIME       NOT NULL,
    order_status                VARCHAR(20)    NOT NULL,  -- delivered, cancelled, returned
    promised_delivery_minutes   INT            NOT NULL,  -- 10 or 15
    subtotal_inr                DECIMAL(10,2)  NOT NULL,
    discount_inr                DECIMAL(10,2)  NOT NULL,
    delivery_fee_inr            DECIMAL(6,2)   NOT NULL,
    final_amount_inr            DECIMAL(10,2)  NOT NULL,
    payment_method              VARCHAR(20)    NOT NULL,  -- upi, card, cod, wallet
    coupon_code                 VARCHAR(30),
    INDEX idx_ord_customer (customer_id),
    INDEX idx_ord_store    (store_id),
    INDEX idx_ord_ts       (order_timestamp),
    INDEX idx_ord_status   (order_status),
    CONSTRAINT fk_orders_customer
      FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    CONSTRAINT fk_orders_store
      FOREIGN KEY (store_id)    REFERENCES dark_stores(store_id)
) ENGINE=InnoDB;


-- ---------------------------------------------------------------------
-- 6. order_items  -- one row per SKU in an order
-- ---------------------------------------------------------------------
CREATE TABLE order_items (
    order_item_id   BIGINT          PRIMARY KEY,
    order_id        BIGINT          NOT NULL,
    product_id      INT             NOT NULL,
    quantity        INT             NOT NULL,
    unit_price_inr  DECIMAL(8,2)    NOT NULL,
    item_total_inr  DECIMAL(10,2)   NOT NULL,
    INDEX idx_oi_order   (order_id),
    INDEX idx_oi_product (product_id),
    CONSTRAINT fk_oi_order
      FOREIGN KEY (order_id)   REFERENCES orders(order_id),
    CONSTRAINT fk_oi_product
      FOREIGN KEY (product_id) REFERENCES products(product_id)
) ENGINE=InnoDB;


-- ---------------------------------------------------------------------
-- 7. deliveries  -- the fulfilment event for each (non-cancelled) order
-- ---------------------------------------------------------------------
CREATE TABLE deliveries (
    delivery_id              BIGINT        PRIMARY KEY,
    order_id                 BIGINT        NOT NULL UNIQUE,
    rider_id                 INT           NOT NULL,
    pickup_timestamp         DATETIME      NOT NULL,
    delivery_timestamp       DATETIME      NOT NULL,
    actual_delivery_minutes  DECIMAL(5,2)  NOT NULL,
    distance_km              DECIMAL(4,2)  NOT NULL,
    rider_payout_inr         DECIMAL(6,2)  NOT NULL,
    sla_breached             TINYINT(1)    NOT NULL,
    INDEX idx_del_rider (rider_id),
    INDEX idx_del_breach (sla_breached),
    CONSTRAINT fk_del_order
      FOREIGN KEY (order_id) REFERENCES orders(order_id),
    CONSTRAINT fk_del_rider
      FOREIGN KEY (rider_id) REFERENCES riders(rider_id)
) ENGINE=InnoDB;


-- ---------------------------------------------------------------------
-- 8. weather_log  -- hourly weather observation per city
-- ---------------------------------------------------------------------
CREATE TABLE weather_log (
    weather_id          BIGINT         PRIMARY KEY,
    city                VARCHAR(50)    NOT NULL,
    observation_ts      DATETIME       NOT NULL,
    temperature_c       DECIMAL(4,1)   NOT NULL,
    rainfall_mm         DECIMAL(5,2)   NOT NULL,
    weather_condition   VARCHAR(30)    NOT NULL,  -- clear, cloudy, light_rain, heavy_rain
    INDEX idx_wx_city_ts (city, observation_ts)
) ENGINE=InnoDB;


-- =====================================================================
-- END OF SCHEMA
-- =====================================================================
