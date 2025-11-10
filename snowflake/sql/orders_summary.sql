CREATE OR REPLACE TABLE retail_gold.orders_summary AS
SELECT
    customer_id,
    COUNT(order_id) AS total_orders,
    SUM(order_amount) AS total_revenue
FROM retail_silver.orders
GROUP BY customer_id;
