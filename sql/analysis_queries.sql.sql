SELECT version();

SELECT COUNT(*) AS total_customers FROM customers;
SELECT COUNT(*) AS total_orders FROM orders;
SELECT COUNT(*) AS total_order_items FROM order_items;
SELECT COUNT(*) AS total_payments FROM payments;
SELECT COUNT(*) AS total_products FROM products;

SELECT * FROM customers LIMIT 5;
SELECT * FROM orders LIMIT 5;
SELECT * FROM order_items LIMIT 5;
SELECT * FROM payments LIMIT 5;
SELECT * FROM products LIMIT 5;

--Total Revenue
SELECT
    ROUND(SUM(payment_value)::NUMERIC, 2) AS total_revenue
FROM payments;

--Average Order Value
SELECT
    ROUND(
        (SUM(payment_value) / COUNT(DISTINCT order_id))::NUMERIC,
        2
    ) AS average_order_value
FROM payments;

--Monthly Revenue Trend
SELECT
    DATE_TRUNC('month', o.order_purchase_timestamp) AS month,
    ROUND(SUM(p.payment_value)::NUMERIC,2) AS revenue
FROM orders o
JOIN payments p
ON o.order_id = p.order_id
GROUP BY month
ORDER BY month;

--Order Status Distribution
SELECT
    order_status,
    COUNT(*) AS total_orders
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;

--Top 10 States by Revenue
SELECT
    c.customer_state,
    ROUND(SUM(p.payment_value)::NUMERIC,2) AS revenue
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id
JOIN payments p
ON o.order_id = p.order_id
GROUP BY c.customer_state
ORDER BY revenue DESC
LIMIT 10;

--Top Product Categories by Revenue
SELECT
    pr.product_category_name,
    ROUND(SUM(oi.price)::NUMERIC,2) AS revenue
FROM order_items oi
JOIN products pr
ON oi.product_id = pr.product_id
GROUP BY pr.product_category_name
ORDER BY revenue DESC
LIMIT 10;

--Top 10 Customers by Revenue
SELECT
    c.customer_unique_id,
    ROUND(SUM(p.payment_value)::NUMERIC,2) AS total_spent
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id
JOIN payments p
ON o.order_id = p.order_id
GROUP BY c.customer_unique_id
ORDER BY total_spent DESC
LIMIT 10;

--Payment Method Analysis
SELECT
    payment_type,
    COUNT(*) AS transactions,
    ROUND(AVG(payment_value)::NUMERIC,2) AS avg_payment
FROM payments
GROUP BY payment_type
ORDER BY transactions DESC;

--Average Delivery Time
SELECT
    AVG(
        order_delivered_customer_date -
        order_purchase_timestamp
    ) AS avg_delivery_time
FROM orders
WHERE order_status = 'delivered';

--Repeat Customers
SELECT
    COUNT(*) AS repeat_customers
FROM
(
    SELECT
        customer_id
    FROM orders
    GROUP BY customer_id
    HAVING COUNT(order_id) > 1
) t;

--Monthly Order Growth
SELECT
    month,
    total_orders,
    total_orders -
    LAG(total_orders)
    OVER(ORDER BY month) AS growth
FROM
(
    SELECT
        DATE_TRUNC('month', order_purchase_timestamp) AS month,
        COUNT(*) AS total_orders
    FROM orders
    GROUP BY month
) t;

--Customer Revenue Ranking
SELECT
    customer_unique_id,
    total_spent,
    RANK() OVER(ORDER BY total_spent DESC) AS customer_rank
FROM
(
    SELECT
        c.customer_unique_id,
        SUM(p.payment_value) AS total_spent
    FROM customers c
    JOIN orders o
    ON c.customer_id=o.customer_id
    JOIN payments p
    ON o.order_id=p.order_id
    GROUP BY c.customer_unique_id
) t;

