use last_mile_delivery_services;
select * from customers;
desc deliveries;
select * from deliveries;
select * from drivers;
select * from orders;
select * from vehicles;

-- SPRINT 3

-- Q1. What is the total number of customers?
SELECT COUNT(*) AS total_customers
FROM customers;

-- Q2. What is the total number of orders?
SELECT COUNT(*) AS total_orders
FROM orders;

--  Q3. What is the total number of deliveries?
SELECT COUNT(*) AS total_deliveries
FROM deliveries;

-- Q4. What are the different service types available?
SELECT DISTINCT service_type
FROM orders;

-- Q5. How many drivers are currently active?
SELECT COUNT(*) AS active_drivers
FROM drivers
WHERE is_active = 'Yes';

-- Q6. What are the different vehicle types?
SELECT DISTINCT vehicle_type
FROM vehicles;

-- Q7. What is the total order value?
SELECT ROUND(SUM(total_value),2) AS total_order_value
FROM orders;

-- Q8. What is the average package weight?
SELECT ROUND(AVG(package_weight_kg),2)
AS average_package_weight
FROM orders;

-- SPRINT 4
-- 1: Which delivery zones generate the most orders?
WITH zone_orders AS
(
    SELECT
        delivery_zone_id,
        COUNT(order_id) AS total_orders
    FROM orders
    GROUP BY delivery_zone_id
)
SELECT *
FROM zone_orders
ORDER BY total_orders DESC;

-- 2: Which service type is most popular?
WITH service_orders AS
(
    SELECT
        service_type,
        COUNT(order_id) AS total_orders
    FROM orders
    GROUP BY service_type
)
SELECT *
FROM service_orders
ORDER BY total_orders DESC;

-- 3: What is the distribution of orders by priority?
WITH priority_orders AS
(
    SELECT
        priority,
        COUNT(order_id) AS total_orders
    FROM orders
    GROUP BY priority
)
SELECT *
FROM priority_orders
ORDER BY total_orders DESC;

-- 4: Which service type generates the highest order value?
WITH monthly_orders AS
(
    SELECT
        DATE_FORMAT(order_date, '%Y-%m') AS order_month,
        COUNT(order_id) AS total_orders
    FROM orders
    GROUP BY DATE_FORMAT(order_date, '%Y-%m')
)
SELECT *
FROM monthly_orders
ORDER BY order_month;

-- 5: What is the average order value by service type?
WITH service_revenue AS
(
    SELECT
        service_type,
        SUM(total_value) AS total_order_value
    FROM orders
    GROUP BY service_type
)
SELECT
    service_type,
    ROUND(total_order_value, 2) AS total_order_value
FROM service_revenue
ORDER BY total_order_value DESC;

-- 6: What is the average order value by service type?
WITH service_average AS
(
    SELECT
        service_type,
        AVG(total_value) AS average_order_value
    FROM orders
    GROUP BY service_type
)
SELECT
    service_type,
    ROUND(average_order_value, 2) AS average_order_value
FROM service_average
ORDER BY average_order_value DESC;

-- 4.2
-- Who are the top 10 customers by number of orders?
WITH customer_orders AS
(
    SELECT
        c.customer_id,
        c.customer_name,
        COUNT(o.order_id) AS total_orders
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    GROUP BY
        c.customer_id,
        c.customer_name
)
SELECT *
FROM customer_orders
ORDER BY total_orders DESC
LIMIT 10;

-- Which customers generate the highest order value?
WITH customer_revenue AS
(
    SELECT
        c.customer_id,
        c.customer_name,
        SUM(o.total_value) AS total_spending
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    GROUP BY
        c.customer_id,
        c.customer_name
)
SELECT
    customer_id,
    customer_name,
    ROUND(total_spending, 2) AS total_spending
FROM customer_revenue
ORDER BY total_spending DESC
LIMIT 10;

-- Which zones have the most active customers?
WITH zone_customers AS
(
    SELECT
        delivery_zone_id,
        COUNT(DISTINCT customer_id) AS active_customers,
        COUNT(order_id) AS total_orders
    FROM orders
    GROUP BY delivery_zone_id
)
SELECT *
FROM zone_customers
ORDER BY active_customers DESC;

-- Compare customer activity across delivery zones.
select delivery_zone_id,count(distinct o.customer_id) as active_customers
from orders o
group by delivery_zone_id
order by active_customers desc;

-- Look at differences between business and individual customers. 
WITH customer_summary AS
(
    SELECT
        c.customer_type,
        c.customer_id,
        COUNT(o.order_id) AS total_orders,
        SUM(o.total_value) AS total_value
    FROM customers c
    LEFT JOIN orders o
        ON c.customer_id = o.customer_id
    GROUP BY
        c.customer_type,
        c.customer_id
)
SELECT
    customer_type,
    COUNT(customer_id) AS total_customers,
    SUM(total_orders) AS total_orders,
    ROUND(SUM(total_value), 2) AS total_order_value,
    ROUND(AVG(total_value), 2) AS avg_customer_order_value
FROM customer_summary
GROUP BY customer_type;

-- Examine customer ordering patterns over time.
SELECT
    DATE_FORMAT(order_date, '%Y-%m') AS order_month,
    COUNT(DISTINCT customer_id) AS active_customers,
    COUNT(order_id) AS total_orders
FROM orders
GROUP BY order_month
ORDER BY order_month; 

-- 4.3
-- 1: What is the distribution of delivery statuses?
WITH delivery_status AS
(
    SELECT
        status,
        COUNT(*) AS total_deliveries
    FROM deliveries
    GROUP BY status
)
SELECT *
FROM delivery_status
ORDER BY total_deliveries DESC;

-- 2: What are delivery outcomes across zones?
WITH zone_performance AS
(
    SELECT
        o.delivery_zone_id,
        d.status,
        COUNT(*) AS total_deliveries
    FROM orders o
    JOIN deliveries d
        ON o.order_id = d.order_id
    GROUP BY
        o.delivery_zone_id,
        d.status
)
SELECT *
FROM zone_performance
ORDER BY delivery_zone_id, total_deliveries DESC;

-- 3: What is the average delivery duration by service type?
WITH service_delivery_time AS
(
    SELECT
        o.service_type,
        AVG(d.delivery_duration_min) AS avg_duration
    FROM orders o
    JOIN deliveries d
        ON o.order_id = d.order_id
    WHERE d.status = 'Delivered'
    GROUP BY o.service_type
)
SELECT
    service_type,
    ROUND(avg_duration, 2) AS avg_delivery_duration
FROM service_delivery_time
ORDER BY avg_duration;

-- 4: What is the average delivery distance by service type?
WITH service_distance AS
(
    SELECT
        o.service_type,
        AVG(d.distance_km) AS avg_distance
    FROM orders o
    JOIN deliveries d
        ON o.order_id = d.order_id
    GROUP BY o.service_type
)
SELECT
    service_type,
    ROUND(avg_distance, 2) AS average_distance
FROM service_distance
ORDER BY avg_distance DESC;

-- 5: How does delivery performance change monthly?
WITH monthly_delivery AS
(
    SELECT
        DATE_FORMAT(assigned_date, '%Y-%m') AS delivery_month,
        status,
        COUNT(*) AS total_deliveries
    FROM deliveries
    GROUP BY
        DATE_FORMAT(assigned_date, '%Y-%m'),
        status
)
SELECT *
FROM monthly_delivery
ORDER BY delivery_month;

-- 6: Which zones have the longest delivery durations?
WITH zone_duration AS
(
    SELECT
        o.delivery_zone_id,
        AVG(d.delivery_duration_min) AS avg_duration,
        COUNT(*) AS total_deliveries
    FROM orders o
    JOIN deliveries d
        ON o.order_id = d.order_id
    WHERE d.status = 'Delivered'
    GROUP BY o.delivery_zone_id
)
SELECT
    delivery_zone_id,
    ROUND(avg_duration, 2) AS avg_duration,
    total_deliveries
FROM zone_duration
ORDER BY avg_duration DESC;

-- 4.4
-- Compare the number of deliveries handled by drivers.
WITH driver_deliveries AS
(
    SELECT
        dr.driver_id,
        dr.driver_name,
        COUNT(d.delivery_id) AS total_deliveries
    FROM drivers dr
    LEFT JOIN deliveries d
        ON dr.driver_id = d.driver_id
    GROUP BY
        dr.driver_id,
        dr.driver_name
)
SELECT *
FROM driver_deliveries
ORDER BY total_deliveries DESC;

-- 2: Which drivers have the highest ratings?
WITH driver_ratings AS
(
    SELECT
        driver_id,
        driver_name,
        rating
    FROM drivers
)
SELECT *
FROM driver_ratings
ORDER BY rating DESC;

-- 3: What are delivery outcomes by driver?
WITH driver_performance AS
(
    SELECT
        dr.driver_name,
        d.status,
        COUNT(d.delivery_id) AS total_deliveries
    FROM drivers dr
    JOIN deliveries d
        ON dr.driver_id = d.driver_id
    GROUP BY
        dr.driver_name,
        d.status
)
SELECT *
FROM driver_performance
ORDER BY driver_name;

-- 4: What is the average delivery duration by driver?
WITH driver_duration AS
(
    SELECT
        dr.driver_id,
        dr.driver_name,
        AVG(d.delivery_duration_min) AS avg_duration,
        COUNT(d.delivery_id) AS total_deliveries
    FROM drivers dr
    JOIN deliveries d
        ON dr.driver_id = d.driver_id
    WHERE d.status = 'Delivered'
    GROUP BY
        dr.driver_id,
        dr.driver_name
)
SELECT
    driver_id,
    driver_name,
    ROUND(avg_duration, 2) AS avg_duration,
    total_deliveries
FROM driver_duration
ORDER BY avg_duration;

-- 5: Which vehicle types are used most frequently?
WITH vehicle_usage AS
(
    SELECT
        v.vehicle_type,
        COUNT(d.delivery_id) AS total_deliveries
    FROM vehicles v
    LEFT JOIN deliveries d
        ON v.vehicle_id = d.vehicle_id
    GROUP BY v.vehicle_type
)
SELECT *
FROM vehicle_usage
ORDER BY total_deliveries DESC;

-- 6: How does delivery performance differ by vehicle type?
WITH vehicle_performance AS
(
    SELECT
        v.vehicle_type,
        d.status,
        COUNT(d.delivery_id) AS total_deliveries,
        AVG(d.delivery_duration_min) AS avg_duration
    FROM vehicles v
    JOIN deliveries d
        ON v.vehicle_id = d.vehicle_id
    GROUP BY
        v.vehicle_type,
        d.status
)
SELECT
    vehicle_type,
    status,
    total_deliveries,
    ROUND(avg_duration, 2) AS avg_duration
FROM vehicle_performance
ORDER BY vehicle_type, status;

-- 4.5
-- 1: Which deliveries required multiple attempts?
WITH multiple_attempts AS
(
    SELECT
        delivery_id,
        order_id,
        delivery_attempt,
        status
    FROM deliveries
)
SELECT *
FROM multiple_attempts
WHERE delivery_attempt > 1
ORDER BY delivery_attempt DESC;

-- 2: How many deliveries exist for each attempt number?
WITH attempt_summary AS
(
    SELECT
        delivery_attempt,
        COUNT(*) AS total_deliveries
    FROM deliveries
    GROUP BY delivery_attempt
)
SELECT *
FROM attempt_summary
ORDER BY delivery_attempt;

-- 3: Which orders required more than one attempt?
WITH order_attempts AS
(
    SELECT
        order_id,
        COUNT(*) AS delivery_records,
        MAX(delivery_attempt) AS maximum_attempt
    FROM deliveries
    GROUP BY order_id
)
SELECT *
FROM order_attempts
WHERE maximum_attempt > 1
ORDER BY maximum_attempt DESC;

-- 4: What is the distribution of statuses across attempts?
WITH attempt_status AS
(
    SELECT
        delivery_attempt,
        status,
        COUNT(*) AS total_deliveries
    FROM deliveries
    GROUP BY
        delivery_attempt,
        status
)
SELECT *
FROM attempt_status
ORDER BY delivery_attempt, status;

-- 5: Which zones have the most failed deliveries?
WITH failed_zone_deliveries AS
(
    SELECT
        o.delivery_zone_id,
        COUNT(*) AS failed_deliveries
    FROM orders o
    JOIN deliveries d
        ON o.order_id = d.order_id
    WHERE d.status = 'Failed'
    GROUP BY o.delivery_zone_id
)
SELECT *
FROM failed_zone_deliveries
ORDER BY failed_deliveries DESC;

-- 6: Compare orders with one attempt and multiple attempts
WITH order_attempts AS
(
    SELECT
        order_id,
        MAX(delivery_attempt) AS max_attempt,
        COUNT(*) AS delivery_records,
        SUM(
            CASE
                WHEN status = 'Delivered' THEN 1
                ELSE 0
            END
        ) AS delivered_records,
        SUM(
            CASE
                WHEN status = 'Failed' THEN 1
                ELSE 0
            END
        ) AS failed_records
    FROM deliveries
    GROUP BY order_id
),
attempt_category AS
(
    SELECT
        CASE
            WHEN max_attempt = 1 THEN 'One Attempt'
            ELSE 'Multiple Attempts'
        END AS attempt_type,
        order_id,
        delivery_records,
        delivered_records,
        failed_records
    FROM order_attempts
)
SELECT
    attempt_type,
    COUNT(*) AS total_orders,
    SUM(delivery_records) AS total_delivery_records,
    SUM(delivered_records) AS delivered_records,
    SUM(failed_records) AS failed_records
FROM attempt_category
GROUP BY attempt_type;
