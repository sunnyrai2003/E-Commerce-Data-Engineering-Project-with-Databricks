-- Run after Gold fact notebook.
SELECT COUNT(*) AS fact_rows, COUNT(DISTINCT order_item_id) AS unique_items
FROM ecommerce.gold.gld_fact_order_items;

SELECT COUNT(*) AS view_rows, COUNT(DISTINCT order_id) AS orders,
       SUM(quantity) AS units, SUM(sales_amount) AS revenue_inr
FROM ecommerce.gold.fact_transactions_denorm;

SELECT category_name, SUM(sales_amount) AS revenue_inr
FROM ecommerce.gold.fact_transactions_denorm
GROUP BY category_name ORDER BY revenue_inr DESC;

SELECT date_id, COUNT(DISTINCT order_id) AS orders, SUM(sales_amount) AS revenue_inr
FROM ecommerce.gold.fact_transactions_denorm
GROUP BY date_id ORDER BY date_id;

SELECT region, SUM(sales_amount) AS revenue_inr
FROM ecommerce.gold.fact_transactions_denorm
GROUP BY region ORDER BY revenue_inr DESC;

SELECT hour_of_day, SUM(sales_amount) AS revenue_inr
FROM ecommerce.gold.fact_transactions_denorm
GROUP BY hour_of_day ORDER BY hour_of_day;
