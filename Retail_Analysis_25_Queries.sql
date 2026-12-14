
-- =====================================================
-- PROJECT: RETAIL BUSINESS PERFORMANCE ANALYTICS
-- DATABASE: RetailAnalytics
-- DATA PERIOD: 2024-2025
-- CURRENCY: INR
-- TOTAL ANALYSIS QUESTIONS: 25
-- =====================================================

USE RetailAnalytics;


-- Q1. YEAR-WISE SALES ANALYSIS

SELECT
    YEAR(STR_TO_DATE(o.order_date, '%Y-%m-%d')) AS sales_year,
    ROUND(SUM(oi.net_sales), 2) AS total_sales
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY YEAR(STR_TO_DATE(o.order_date, '%Y-%m-%d'))
ORDER BY sales_year;


-- Q2. TOP 10 MONTHS BY SALES

SELECT
    YEAR(STR_TO_DATE(o.order_date, '%Y-%m-%d')) AS sales_year,
    MONTHNAME(STR_TO_DATE(o.order_date, '%Y-%m-%d')) AS month_name,
    ROUND(SUM(oi.net_sales), 2) AS total_sales
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY
    YEAR(STR_TO_DATE(o.order_date, '%Y-%m-%d')),
    MONTH(STR_TO_DATE(o.order_date, '%Y-%m-%d')),
    MONTHNAME(STR_TO_DATE(o.order_date, '%Y-%m-%d'))
ORDER BY total_sales DESC
LIMIT 10;


-- Q3. REVENUE BY PRODUCT CATEGORY

SELECT
    p.category,
    ROUND(SUM(oi.net_sales), 2) AS total_revenue
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY p.category
ORDER BY total_revenue DESC;


-- Q4. PROFIT BY PRODUCT CATEGORY

SELECT
    p.category,
    ROUND(SUM(oi.net_sales), 2) AS revenue,
    ROUND(SUM(oi.total_cost), 2) AS total_cost,
    ROUND(SUM(oi.net_sales - oi.total_cost), 2) AS profit
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY p.category
ORDER BY profit DESC;


-- Q5. PROFIT MARGIN BY PRODUCT CATEGORY

SELECT
    p.category,
    ROUND(
        SUM(oi.net_sales - oi.total_cost)
        / SUM(oi.net_sales) * 100, 2
    ) AS profit_margin
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY p.category
ORDER BY profit_margin DESC;


-- Q6. TOP 10 PRODUCTS BY REVENUE

SELECT
    p.product_name,
    p.category,
    ROUND(SUM(oi.net_sales), 2) AS revenue,
    ROUND(SUM(oi.net_sales - oi.total_cost), 2) AS profit
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY p.product_id, p.product_name, p.category
ORDER BY revenue DESC
LIMIT 10;


-- Q7. SALES CHANNEL PERFORMANCE

SELECT
    o.sales_channel,
    ROUND(SUM(oi.net_sales), 2) AS revenue,
    ROUND(SUM(oi.net_sales - oi.total_cost), 2) AS profit
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY o.sales_channel
ORDER BY revenue DESC;


-- Q8. REGION-WISE PERFORMANCE

SELECT
    s.region,
    ROUND(SUM(oi.net_sales), 2) AS revenue,
    ROUND(SUM(oi.net_sales - oi.total_cost), 2) AS profit
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
JOIN stores s
    ON o.store_id = s.store_id
WHERE o.order_status <> 'Cancelled'
GROUP BY s.region
ORDER BY revenue DESC;


-- Q9. TOP 10 CUSTOMERS BY REVENUE

SELECT
    c.customer_id,
    c.customer_name,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.net_sales), 2) AS revenue
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
JOIN customers c
    ON o.customer_id = c.customer_id
WHERE o.order_status <> 'Cancelled'
GROUP BY c.customer_id, c.customer_name
ORDER BY revenue DESC
LIMIT 10;


-- Q10. YEAR-WISE CANCELLATION ANALYSIS

SELECT
    YEAR(STR_TO_DATE(order_date, '%Y-%m-%d')) AS sales_year,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END)
        AS cancelled_orders,
    ROUND(
        SUM(CASE WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END)
        / COUNT(*) * 100, 2
    ) AS cancellation_rate
FROM orders
GROUP BY YEAR(STR_TO_DATE(order_date, '%Y-%m-%d'))
ORDER BY sales_year;


-- Q11. RETURNS BY PRODUCT CATEGORY

SELECT
    p.category,
    COUNT(DISTINCT r.return_id) AS total_returns,
    ROUND(SUM(r.refund_amount), 2) AS total_refund
FROM returns r
JOIN order_items oi
    ON r.order_item_id = oi.order_item_id
JOIN products p
    ON oi.product_id = p.product_id
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY p.category
ORDER BY total_returns DESC;


-- Q12. CATEGORY-WISE ITEM RETURN RATE

SELECT
    p.category,
    COUNT(DISTINCT oi.order_item_id) AS sold_items,
    COUNT(DISTINCT r.order_item_id) AS returned_items,
    ROUND(
        COUNT(DISTINCT r.order_item_id) * 100.0
        / COUNT(DISTINCT oi.order_item_id), 2
    ) AS return_rate
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
JOIN orders o
    ON oi.order_id = o.order_id
LEFT JOIN returns r
    ON oi.order_item_id = r.order_item_id
WHERE o.order_status <> 'Cancelled'
GROUP BY p.category
ORDER BY return_rate DESC;


-- Q13. ANALYSIS OF RETURN REASONS

SELECT
    r.return_reason,
    COUNT(*) AS total_returns,
    ROUND(SUM(r.refund_amount), 2) AS total_refund
FROM returns r
GROUP BY r.return_reason
ORDER BY total_returns DESC;


-- Q14. AVERAGE ORDER VALUE BY SALES CHANNEL

SELECT
    o.sales_channel,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.net_sales), 2) AS revenue,
    ROUND(
        SUM(oi.net_sales) / COUNT(DISTINCT o.order_id), 2
    ) AS average_order_value
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY o.sales_channel
ORDER BY average_order_value DESC;


-- Q15. TOP 10 STORES BY REVENUE

SELECT
    s.store_name,
    s.city,
    s.region,
    s.store_type,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.net_sales), 2) AS revenue,
    ROUND(SUM(oi.net_sales - oi.total_cost), 2) AS profit
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
JOIN stores s
    ON o.store_id = s.store_id
WHERE o.order_status <> 'Cancelled'
GROUP BY
    s.store_id, s.store_name, s.city, s.region, s.store_type
ORDER BY revenue DESC
LIMIT 10;



-- Q16. CITY-WISE BUSINESS PERFORMANCE

SELECT
    s.city,
    COUNT(DISTINCT s.store_id) AS total_stores,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.net_sales), 2) AS revenue,
    ROUND(SUM(oi.net_sales - oi.total_cost), 2) AS profit
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
JOIN stores s
    ON o.store_id = s.store_id
WHERE o.order_status <> 'Cancelled'
GROUP BY s.city
ORDER BY revenue DESC;


-- Q17. PAYMENT METHOD ANALYSIS

SELECT
    o.payment_method,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.net_sales), 2) AS total_revenue
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY o.payment_method
ORDER BY total_revenue DESC;


-- Q18. DISCOUNT ANALYSIS

SELECT
    ROUND(AVG(o.discount_pct), 2) AS average_discount,
    ROUND(SUM(oi.net_sales), 2) AS total_revenue,
    ROUND(SUM(oi.discount_amount), 2) AS total_discount
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status <> 'Cancelled';


-- Q19. MONTHLY PROFIT ANALYSIS

SELECT
    MONTHNAME(STR_TO_DATE(o.order_date, '%Y-%m-%d')) AS month_name,
    YEAR(STR_TO_DATE(o.order_date, '%Y-%m-%d')) AS sales_year,
    ROUND(SUM(oi.net_sales - oi.total_cost), 2) AS total_profit
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY
    sales_year,
    MONTH(STR_TO_DATE(o.order_date, '%Y-%m-%d')),
    month_name
ORDER BY total_profit DESC
LIMIT 10;


-- Q20. ORDER STATUS ANALYSIS

SELECT
    order_status,
    COUNT(*) AS total_orders,
    ROUND(
        COUNT(*) * 100.0 / (SELECT COUNT(*) FROM orders),
        2
    ) AS percentage
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;



-- Q21. CUSTOMER REPEAT PURCHASE ANALYSIS

SELECT
    CASE
        WHEN order_count = 1 THEN 'One-time Customer'
        ELSE 'Repeat Customer'
    END AS customer_type,
    COUNT(*) AS total_customers
FROM (
    SELECT
        customer_id,
        COUNT(DISTINCT order_id) AS order_count
    FROM orders
    WHERE order_status <> 'Cancelled'
    GROUP BY customer_id
) AS customer_orders
GROUP BY customer_type;


-- Q22. AVERAGE ORDER VALUE BY REGION

SELECT
    s.region,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.net_sales), 2) AS total_revenue,
    ROUND(
        SUM(oi.net_sales) / COUNT(DISTINCT o.order_id), 2
    ) AS average_order_value
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
JOIN stores s
    ON o.store_id = s.store_id
WHERE o.order_status <> 'Cancelled'
GROUP BY s.region
ORDER BY average_order_value DESC;


-- Q23. PROFIT MARGIN BY REGION

SELECT
    s.region,
    ROUND(SUM(oi.net_sales), 2) AS revenue,
    ROUND(SUM(oi.net_sales - oi.total_cost), 2) AS profit,
    ROUND(
        SUM(oi.net_sales - oi.total_cost)
        / SUM(oi.net_sales) * 100, 2
    ) AS profit_margin
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
JOIN stores s
    ON o.store_id = s.store_id
WHERE o.order_status <> 'Cancelled'
GROUP BY s.region
ORDER BY profit_margin DESC;


-- Q24. TOP 10 CITIES BY PROFIT MARGIN

SELECT
    s.city,
    ROUND(SUM(oi.net_sales), 2) AS revenue,
    ROUND(SUM(oi.net_sales - oi.total_cost), 2) AS profit,
    ROUND(
        SUM(oi.net_sales - oi.total_cost)
        / SUM(oi.net_sales) * 100, 2
    ) AS profit_margin
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
JOIN stores s
    ON o.store_id = s.store_id
WHERE o.order_status <> 'Cancelled'
GROUP BY s.city
ORDER BY profit_margin DESC
LIMIT 10;


-- Q25. FINAL BUSINESS KPI DASHBOARD DATA

SELECT
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT o.customer_id) AS total_customers,
    ROUND(SUM(oi.net_sales), 2) AS total_revenue,
    ROUND(SUM(oi.net_sales - oi.total_cost), 2) AS total_profit,
    ROUND(
        SUM(oi.net_sales - oi.total_cost)
        / SUM(oi.net_sales) * 100, 2
    ) AS profit_margin,
    ROUND(
        SUM(oi.net_sales) / COUNT(DISTINCT o.order_id), 2
    ) AS average_order_value
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status <> 'Cancelled';


