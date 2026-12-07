USE supply_chain;

/* =====================================================
   1. On-time % by vendor
   Q: Which vendors have the highest on-time %?
   ===================================================== */

SELECT v.vendor_name,
       COUNT(*) AS items,
       ROUND(100.0 * SUM(1 - f.is_late) / COUNT(*), 1) AS on_time_pct
FROM fact_order_items f
JOIN dim_vendor v ON f.vendor_id = v.vendor_id
WHERE f.delivery_status <> 'Shipping canceled'
GROUP BY v.vendor_name
ORDER BY on_time_pct DESC;

/* =====================================================
   2. Monthly trend with change from last month
   Q: How does on-time % change month over month?
   ===================================================== */

WITH monthly AS (
    SELECT d.month_label,
           ROUND(100.0 * SUM(1 - f.is_late) / COUNT(*), 1) AS on_time_pct
    FROM fact_order_items f
    JOIN dim_date d ON f.order_date_key = d.date_key
    WHERE f.delivery_status <> 'Shipping canceled'
    GROUP BY d.month_label
)
SELECT month_label,
       on_time_pct,
       LAG(on_time_pct) OVER (ORDER BY month_label) AS previous_month,
       on_time_pct - LAG(on_time_pct) OVER (ORDER BY month_label) AS change_pts
FROM monthly;

/* =====================================================
   3. Rank vendors inside each country
   Q: Which vendors have the best on-time performance
      within each country?
   ===================================================== */

WITH vendor_stats AS (
    SELECT v.vendor_name, v.country,
           ROUND(100.0 * SUM(f.is_late) / COUNT(*), 1) AS late_pct
    FROM fact_order_items f
    JOIN dim_vendor v ON f.vendor_id = v.vendor_id
    WHERE f.delivery_status <> 'Shipping canceled'
    GROUP BY v.vendor_name, v.country
)
SELECT *,
       RANK() OVER (PARTITION BY country ORDER BY late_pct ASC) AS rank_in_country
FROM vendor_stats;

/* =====================================================
   4. Average delay days by shipping mode
   Q: Which shipping mode has the highest average delay?
   ===================================================== */

SELECT s.shipping_mode,
       ROUND(AVG(f.delay_days), 1) AS avg_delay_days
FROM fact_order_items f
JOIN dim_shipping_mode s
    ON f.shipping_mode_id = s.shipping_mode_id
WHERE f.is_late = 1
  AND f.delivery_status <> 'Shipping canceled'
GROUP BY s.shipping_mode
ORDER BY avg_delay_days DESC;

/* =====================================================
   5. Late % by region and market
   Q: Which regions and markets have the highest late %?
   ===================================================== */

SELECT g.order_region,
       g.market,
       ROUND(100.0 * SUM(f.is_late) / COUNT(*), 1) AS late_pct
FROM fact_order_items f
JOIN dim_geography g
    ON f.region_id = g.region_id
WHERE f.delivery_status <> 'Shipping canceled'
GROUP BY g.order_region, g.market
ORDER BY late_pct DESC;

/* =====================================================
   6. Late % by product category
   Q: Which categories have the highest late delivery %?
   ===================================================== */

SELECT p.category_name,
       ROUND(100.0 * SUM(f.is_late) / COUNT(*), 1) AS late_pct
FROM fact_order_items f
JOIN dim_product p
    ON f.product_card_id = p.product_card_id
WHERE f.delivery_status <> 'Shipping canceled'
GROUP BY p.category_name
ORDER BY late_pct DESC;

/* =====================================================
   7. Ten worst products by average delay
   Q: Which products have the highest average delay?
   ===================================================== */

SELECT p.product_name,
       ROUND(AVG(f.delay_days), 1) AS avg_delay_days
FROM fact_order_items f
JOIN dim_product p
    ON f.product_card_id = p.product_card_id
WHERE f.is_late = 1
  AND f.delivery_status <> 'Shipping canceled'
GROUP BY p.product_card_id, p.product_name
HAVING COUNT(*) >= 20
ORDER BY avg_delay_days DESC
LIMIT 10;

/* =====================================================
   8. Cancelled items by month
   Q: How many items were cancelled each month?
   ===================================================== */

SELECT d.month_label,
       COUNT(*) AS cancelled_items
FROM fact_order_items f
JOIN dim_date d
    ON f.order_date_key = d.date_key
WHERE f.delivery_status = 'Shipping canceled'
GROUP BY d.month_label
ORDER BY d.month_label;

/* =====================================================
   9. Zero scheduled days but actual days > 0
   Q: Which shipments have unexpected delivery times?
   ===================================================== */

SELECT order_id,
       order_item_id,
       days_for_shipment_scheduled,
       days_for_shipping_real,
       delay_days
FROM fact_order_items
WHERE days_for_shipment_scheduled = 0
  AND days_for_shipping_real > 0
ORDER BY days_for_shipping_real DESC;

/* =====================================================
   10. Missing values per column
   Q: How many missing values exist in each column?
   ===================================================== */

SELECT COUNT(*) - COUNT(vendor_id)       AS missing_vendor_id,
       COUNT(*) - COUNT(delay_days)      AS missing_delay_days,
       COUNT(*) - COUNT(delivery_status) AS missing_delivery_status
FROM fact_order_items;
/* =====================================================
   11. Rolling 3-month average of on-time %
   Q: How is on-time delivery performance changing?
   ===================================================== */

WITH monthly AS (
    SELECT d.month_label,
           ROUND(
               100.0 * SUM(1 - f.is_late) / COUNT(*), 1
           ) AS on_time_pct
    FROM fact_order_items f
    JOIN dim_date d
        ON f.order_date_key = d.date_key
    WHERE f.delivery_status <> 'Shipping canceled'
    GROUP BY d.month_label
)
SELECT month_label,
       on_time_pct,
       ROUND(
           AVG(on_time_pct) OVER (
               ORDER BY month_label
               ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
           ), 1
       ) AS rolling_3_month_avg
FROM monthly
ORDER BY month_label;

/* =====================================================
   12. Late % by weekday of order
   Q: Which weekdays have the highest late delivery %?
   ===================================================== */

SELECT d.weekday,
       ROUND(100.0 * SUM(f.is_late) / COUNT(*), 1) AS late_pct
FROM fact_order_items f
JOIN dim_date d
    ON f.order_date_key = d.date_key
WHERE f.delivery_status <> 'Shipping canceled'
GROUP BY d.weekday
ORDER BY FIELD(
    d.weekday,
    'Monday', 'Tuesday', 'Wednesday',
    'Thursday', 'Friday', 'Saturday', 'Sunday'
);

/* =====================================================
   13. Late % by shipping mode
   Q: Which shipping mode has the highest late delivery %?
   ===================================================== */

SELECT s.shipping_mode,
       COUNT(*) AS items,
       ROUND(100.0 * SUM(f.is_late) / COUNT(*), 1) AS late_pct
FROM fact_order_items f
JOIN dim_shipping_mode s
    ON f.shipping_mode_id = s.shipping_mode_id
WHERE f.delivery_status <> 'Shipping canceled'
GROUP BY s.shipping_mode
ORDER BY late_pct DESC;