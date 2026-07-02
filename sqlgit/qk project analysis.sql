-- =====================================================================
-- QuickKart — Business Questions
-- =====================================================================
-- Q1. Which dark stores are profitable, and which are losing money?
-- Q2. What's causing late deliveries, and where are they worst?
-- Q3. Does a bad first delivery make customers stop ordering?
-- Q4. Who are our most valuable customers, and do new customers come back?
-- Q5. Are our discounts and coupons actually worth the money we spend?
-- =====================================================================


use quickkart;
select store_id, city, area 
from dark_stores;

-- Q1
select s.store_id, s.city, s.area, 
count(o.order_id) as total_orders
from dark_stores s
join orders o on o.store_id = s.store_id
group by s.store_id, s.city, s.area
order by total_orders desc;

select s.store_id, s.city, s.area, 
count(o.order_id) as total_orders,
sum(o.final_amount_inr)as total_revenue,
round(avg(o.final_amount_inr), 0) as avg_order_value
from dark_stores s
join orders o on o.store_id = s.store_id
group by s.store_id, s.city, s.area
order by total_orders desc;

select s.store_id, s.city, 
sum(o.final_amount_inr) as total_revenue,
sum(oi.quantity * p.cost_price) as product_cost
from dark_stores s
join orders o on o.store_id = s.store_id
join order_items oi on oi.order_id = o.order_id
join products p on p.product_id = oi.product_id
where o.order_status = 'delivered'
group by s.store_id, s.city
order by total_revenue desc;

SELECT SUM(final_amount_inr) AS revenue_correct
FROM   orders
WHERE  order_status = 'delivered';

WITH 
STORE_REVENUE AS (SELECT O.STORE_ID, SUM(O.FINAL_AMOUNT_INR) AS TOTAL_REVENUE 
FROM ORDERS O WHERE O.ORDER_STATUS = 'DELIVERED' GROUP BY O.STORE_ID), 

STORE_PRODUCT_COST AS (SELECT O.STORE_ID, SUM(OI.QUANTITY * P.COST_PRICE) AS PRODUCT_COST
FROM ORDERS O JOIN ORDER_ITEMS OI ON OI.ORDER_ID = O.ORDER_ID
JOIN PRODUCTS P ON P.PRODUCT_ID = OI.PRODUCT_ID
WHERE O.ORDER_STATUS = 'DELIVERED'
GROUP BY O.STORE_ID) 
SELECT S.STORE_ID, S.CITY, 	R.TOTAL_REVENUE, C.PRODUCT_COST, (R.TOTAL_REVENUE - C.PRODUCT_COST) AS GROSS_MARGIN
FROM DARK_STORES S
JOIN STORE_REVENUE R ON R.STORE_ID = S.STORE_ID
JOIN STORE_PRODUCT_COST C ON C.STORE_ID = S.STORE_ID
ORDER BY GROSS_MARGIN DESC;


WITH 
STORE_REVENUE AS (SELECT O.STORE_ID, SUM(O.FINAL_AMOUNT_INR) AS TOTAL_REVENUE 
FROM ORDERS O WHERE O.ORDER_STATUS = 'DELIVERED' GROUP BY O.STORE_ID), 

STORE_PRODUCT_COST AS (SELECT O.STORE_ID, SUM(OI.QUANTITY * P.COST_PRICE) AS PRODUCT_COST
FROM ORDERS O JOIN ORDER_ITEMS OI ON OI.ORDER_ID = O.ORDER_ID
JOIN PRODUCTS P ON P.PRODUCT_ID = OI.PRODUCT_ID
WHERE O.ORDER_STATUS = 'DELIVERED'
GROUP BY O.STORE_ID),
STORE_RIDER_COST AS (SELECT O.STORE_ID, SUM(D.RIDER_PAYOUT_INR) AS RIDER_COST
FROM ORDERS O JOIN DELIVERIES D ON D.ORDER_ID = O.ORDER_ID
GROUP BY O.STORE_ID)
SELECT S.STORE_ID, S.CITY, 	R.TOTAL_REVENUE, C.PRODUCT_COST, RD.RIDER_COST, (R.TOTAL_REVENUE - C.PRODUCT_COST - RD.RIDER_COST)
AS MARGIN_AFTER_RIDERS
FROM DARK_STORES S
JOIN STORE_REVENUE R ON R.STORE_ID = S.STORE_ID
JOIN STORE_PRODUCT_COST C ON C.STORE_ID = S.STORE_ID
JOIN STORE_RIDER_COST RD ON RD.STORE_ID = S.STORE_ID
ORDER BY MARGIN_AFTER_RIDERS DESC;





WITH store_revenue AS (
    SELECT  o.store_id,
            SUM(o.final_amount_inr) AS total_revenue
    FROM    orders o
    WHERE   o.order_status = 'delivered'
    GROUP BY o.store_id
),
store_product_cost AS (
    SELECT  o.store_id,
            SUM(oi.quantity * p.cost_price) AS product_cost
    FROM    orders o
    JOIN    order_items oi ON oi.order_id  = o.order_id
    JOIN    products p     ON p.product_id = oi.product_id
    WHERE   o.order_status = 'delivered'
    GROUP BY o.store_id
),
store_rider_cost AS (
    SELECT  o.store_id,
            SUM(d.rider_payout_inr) AS rider_cost
    FROM    orders o
    JOIN    deliveries d ON d.order_id = o.order_id
    GROUP BY o.store_id
)
SELECT  s.store_id, s.city,
        r.total_revenue,
        c.product_cost,
        rd.rider_cost,
        s.monthly_rent_inr * 12 AS annual_rent,
        (r.total_revenue - c.product_cost - rd.rider_cost - s.monthly_rent_inr * 12) AS annual_contribution_margin
FROM    dark_stores s
JOIN    store_revenue       r  ON r.store_id  = s.store_id
JOIN    store_product_cost  c  ON c.store_id  = s.store_id
JOIN    store_rider_cost    rd ON rd.store_id = s.store_id
ORDER BY annual_contribution_margin DESC;

SELECT  store_id,
        monthly_rent_inr,
        monthly_rent_inr * 12 AS annual_rent
FROM    dark_stores
ORDER BY monthly_rent_inr DESC
LIMIT 5;

SELECT  store_id,
        city,
        launch_date,
        TIMESTAMPDIFF(MONTH, launch_date, '2026-04-30') AS months_open
FROM    dark_stores
ORDER BY launch_date DESC
LIMIT 10;
--     Q1- STATUS: DONE → all 40 stores negative; rent is the killer.

-- Q2.1. COUNTING DELIVERIES PER STORE

SELECT S.STORE_ID, S.CITY, COUNT(D.DELIVERY_ID) AS TOTAL_DELIVERIES
FROM DELIVERIES D
JOIN ORDERS O ON O.ORDER_ID = D.ORDER_ID
JOIN DARK_STORES S ON S.STORE_ID = O.STORE_ID
GROUP BY S.STORE_ID, S.CITY
ORDER BY TOTAL_DELIVERIES DESC;
-- COUNTED

-- Q2.2 CALCULATING SLA BREACH RATE

SELECT S.STORE_ID, S.CITY, COUNT(D.DELIVERY_ID) AS TOTAL_DELIVERIES,
SUM(D.SLA_BREACHED) AS BREACHES,
ROUND(100 * AVG(D.SLA_BREACHED), 1) AS BREACH_PERCENT
FROM DELIVERIES D 
JOIN ORDERS O ON O.ORDER_ID = D.ORDER_ID
JOIN DARK_STORES S ON S.STORE_ID = O.STORE_ID
GROUP BY S.STORE_ID, S.CITY
ORDER BY BREACH_PERCENT DESC;
-- RESULT - BREACH RATE IS UNIFORM AND NOT DRASTICALLY DIFFERENT ACROSS STORES HENCE, THIS IS NOT THE PROBLEM.

-- Q2.3 - AVG BREACH RATE
SELECT  COUNT(*)                            AS total_deliveries,
        SUM(d.sla_breached)                 AS total_breaches,
        ROUND(100 * AVG(d.sla_breached), 1) AS overall_breach_percent
FROM    deliveries d;

-- Q2.4 - BREACH RATE BY HOUR OF THE DAY
SELECT HOUR(O.ORDER_TIMESTAMP) AS ORDER_HOUR,
COUNT(*) AS DELIVERIES,
ROUND(100 * AVG(D.SLA_BREACHED), 1) AS BREACH_PERCENT
FROM ORDERS O 
JOIN DELIVERIES D ON D.ORDER_ID = O.ORDER_ID
GROUP BY HOUR(O.ORDER_TIMESTAMP)
ORDER BY ORDER_HOUR;
--  Breaches spike at lunch (12-1pm) and dinner (7-9pm),
-- matching peak order volume → systemic peak-capacity problem, not store-driven.
-- NOTE: 6pm and 7pm have near-equal volume but 7pm breaches jump sharply →
-- volume alone doesn't explain it. Suspect carry-over pile-up or weather.

-- Q2.4- BREACH RATE BY WEATHER CONDITIONS
SELECT W.WEATHER_CONDITION, COUNT(*) AS DELIVERIES,
ROUND(100 * AVG(D.SLA_BREACHED), 1) AS BREACH_PERCENT
FROM ORDERS O 
JOIN DELIVERIES D ON D.ORDER_ID = O.ORDER_ID
JOIN DARK_STORES S ON S.STORE_ID = O.STORE_ID
JOIN WEATHER_LOG W ON W.CITY = S.CITY
AND W. OBSERVATION_TS = DATE_ADD(DATE(O.ORDER_TIMESTAMP), INTERVAL HOUR(O.ORDER_TIMESTAMP) HOUR)
GROUP BY W.WEATHER_CONDITION
ORDER BY BREACH_PERCENT DESC; 
-- FINDING (Q2.4): Weather is the dominant breach driver.
-- clear ~baseline, light_rain 35%, heavy_rain 75.5% (n=3,053 — solid sample).
-- Rain makes a breach ~7x more likely. Explains the 7pm spike (evening rain
-- stacking on dinner volume). Q2 ANSWER: breaches are weather-driven, not store-driven.

--  Q3  Does a bad first delivery reduce repeat ordering?

WITH FIRST_ORDER AS (SELECT CUSTOMER_ID, MIN(ORDER_TIMESTAMP) AS FIRST_ORDER_TIME
FROM ORDERS 
GROUP BY CUSTOMER_ID), 
FIRST_ORDER_QUALITY AS (SELECT FO.CUSTOMER_ID, D.SLA_BREACHED AS FIRST_WAS_LATE
FROM FIRST_ORDER FO 
JOIN ORDERS O ON O.CUSTOMER_ID = FO.CUSTOMER_ID
AND O.ORDER_TIMESTAMP = FO.FIRST_ORDER_TIME 
JOIN DELIVERIES D ON O.ORDER_ID = D.ORDER_ID), 
LIFETIME AS (SELECT CUSTOMER_ID, COUNT(*) AS TOTAL_ORDERS
FROM ORDERS 
GROUP BY CUSTOMER_ID)
SELECT Q.FIRST_WAS_LATE, COUNT(*) AS CUSTOMERS,
ROUND(AVG(L.TOTAL_ORDERS), 2) AS AVG_LIFETIME_ORDERS,
ROUND(100 * AVG(CASE WHEN L.TOTAL_ORDERS = 1 THEN 1 ELSE 0 END), 1) AS PCT_NEVER_RETURNED
FROM FIRST_ORDER_QUALITY Q 
JOIN LIFETIME L ON L.CUSTOMER_ID = Q.CUSTOMER_ID
GROUP BY Q.FIRST_WAS_LATE;	
-- FINDING (Q3): A late FIRST delivery strongly predicts churn.
-- First order LATE  → 54% never return, avg 3.56 lifetime orders.
-- First order ON-TIME → 21% never return, avg 5.60 lifetime orders.
-- A bad first delivery ~2.5x's the churn rate and costs ~2 orders/customer.
-- LINKS Q2→Q1: late deliveries (rain-driven) churn customers → deepen the
-- profitability hole. (Correlation, not proven causation — but large & plausible.)

-- Q4.1  RFM base table — recency, frequency, monetary per customer

SELECT CUSTOMER_ID, DATEDIFF( '2026-04-30', MAX(ORDER_TIMESTAMP) ) AS RECENCY_DAYS,
COUNT(*) AS FREQUENCY,
ROUND(SUM(FINAL_AMOUNT_INR), 0) AS MONETARY
FROM ORDERS 
WHERE ORDER_STATUS = 'DELIVERED'
GROUP BY CUSTOMER_ID 
ORDER BY MONETARY DESC;

-- Q4.2  RFM scoring — turn raw R/F/M into 1-5 quintile scores

WITH CUSTOMER_STATS AS ( SELECT CUSTOMER_ID, COUNT(*) AS TOTAL_ORDERS,
ROUND(SUM(FINAL_AMOUNT_INR), 0) AS TOTAL_SPEND
FROM ORDERS
WHERE ORDER_STATUS = 'DELIVERED'
GROUP BY CUSTOMER_ID)
SELECT CASE WHEN TOTAL_ORDERS = 1 THEN '1.ONE TIME'
WHEN TOTAL_ORDERS BETWEEN 2 AND 4 THEN '2.CASUAL'
WHEN TOTAL_ORDERS BETWEEN 5 AND 9 THEN '3.REGULAR'
ELSE '4.LOYAL' 
END AS SEGMENT,
COUNT(*) AS NUM_CUSTOMERS,
ROUND(AVG(TOTAL_ORDERS), 1) AS AVG_ORDERS,
ROUND(AVG(TOTAL_SPEND), 0) AS AVG_SPEND,
ROUND(SUM(TOTAL_SPEND), 0) AS SEGMENT_TOTAL_REVENUE
FROM CUSTOMER_STATS
GROUP BY SEGMENT
ORDER BY SEGMENT;
-- FINDING (Q4): Revenue is concentrated in repeat customers.
-- One-time: 5,045 custs (25%) but only ₹42L (~5% of rev), ₹836 each.
-- Regular:  8,835 custs → ₹4.96cr (~60% of revenue) — the engine.
-- Loyal:    1,842 custs → ₹9,457 each (highest value/person).
-- Top 2 tiers = 54% of customers but ~80% of revenue.
-- LINKS Q3→Q4: bad first delivery traps potential ₹5,000+ customers at ₹836.


-- Q5  Do coupon-using customers become more valuable?

WITH CUSTOMER_COUPON AS (SELECT  CUSTOMER_ID, COUNT(*) AS TOTAL_ORDERS,
ROUND(SUM(FINAL_AMOUNT_INR), 0) AS TOTAL_SPEND,
ROUND(SUM(DISCOUNT_INR), 0) AS TOTAL_DISCOUNT_RECEIVED,
MAX(CASE WHEN COUPON_CODE IS NOT NULL THEN 1 ELSE 0 END) AS EVER_USED_COUPON
FROM ORDERS
WHERE   ORDER_STATUS = 'delivered'
GROUP BY CUSTOMER_ID)
SELECT  CASE WHEN EVER_USED_COUPON = 1 THEN 'Used coupons'
ELSE 'Never used coupons' END AS CUSTOMER_TYPE,
COUNT(*) AS NUM_CUSTOMERS,
ROUND(AVG(TOTAL_ORDERS), 1) AS AVG_ORDERS,
ROUND(AVG(TOTAL_SPEND), 0) AS AVG_SPEND,
ROUND(AVG(TOTAL_DISCOUNT_RECEIVED), 0) AS AVG_DISCOUNT
FROM CUSTOMER_COUPON
GROUP BY CUSTOMER_TYPE;
-- FINDING (Q5): Coupon users order 72% more (6.7 vs 3.9) and spend 67% more
-- (₹5,566 vs ₹3,334), on just ₹169 avg discount. BUT likely correlation not
-- causation (more orders → more coupon exposure; ₹169 too small to drive ₹2k+ spend).
-- Takeaway: discount spend is modest & not the profit leak — rent (Q1) is.









