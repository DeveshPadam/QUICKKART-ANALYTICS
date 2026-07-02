USE quickkart;

SELECT 'dark_stores' AS table_name, COUNT(*) AS row_count FROM dark_stores UNION ALL
SELECT 'customers',   COUNT(*) FROM customers   UNION ALL
SELECT 'riders',      COUNT(*) FROM riders      UNION ALL
SELECT 'products',    COUNT(*) FROM products    UNION ALL
SELECT 'weather_log', COUNT(*) FROM weather_log UNION ALL
SELECT 'orders',      COUNT(*) FROM orders      UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items UNION ALL
SELECT 'deliveries',  COUNT(*) FROM deliveries;

SELECT  o.order_status,
        COUNT(*)                            AS total_orders,
        COUNT(d.delivery_id)                AS with_delivery,
        COUNT(*) - COUNT(d.delivery_id)     AS without_delivery
FROM    orders o
LEFT JOIN deliveries d ON d.order_id = o.order_id
GROUP BY o.order_status;

SELECT SUM(
         CASE WHEN d.sla_breached <> (d.actual_delivery_minutes > o.promised_delivery_minutes)
              THEN 1 ELSE 0 END
       ) AS mismatches
FROM   orders o
JOIN   deliveries d ON d.order_id = o.order_id;

SELECT MIN(order_timestamp) AS first_order,
       MAX(order_timestamp) AS last_order
FROM   orders;

SELECT ROUND(100 * AVG(sla_breached), 1) AS breach_pct
FROM   deliveries;