-- ============================================================
-- DecodeLabs | Data Analytics | Project 3: SQL Data Analysis
-- Dataset : orders (1,200 e-commerce orders, Jan 2023 - Jun 2025)
-- Dialect : SQLite (MySQL equivalents noted where they differ)
-- Each query starts with a "-- Q<n>:" header so run_queries.py can split them.
-- ============================================================

-- Q1: Dataset size (sanity check after import)
SELECT COUNT(*) AS total_orders
FROM orders;

-- Q2: Preview the first 5 rows
SELECT OrderID, Date, Product, Quantity, UnitPrice, OrderStatus, TotalPrice
FROM orders
LIMIT 5;

-- Q3: Overall business KPIs (COUNT, SUM, AVG)
SELECT COUNT(*)                     AS total_orders,
       COUNT(DISTINCT CustomerID)   AS unique_customers,
       ROUND(SUM(TotalPrice), 2)    AS gross_revenue,
       ROUND(AVG(TotalPrice), 2)    AS avg_order_value
FROM orders;

-- Q4: WHERE (comparison + equality): high-value delivered orders
SELECT OrderID, Date, Product, Quantity, TotalPrice
FROM orders
WHERE OrderStatus = 'Delivered'
  AND TotalPrice > 3000
ORDER BY TotalPrice DESC;

-- Q5: ORDER BY + LIMIT: Top 10 largest orders
SELECT OrderID, Date, Product, Quantity, OrderStatus, TotalPrice
FROM orders
ORDER BY TotalPrice DESC
LIMIT 10;

-- Q6: WHERE with LIKE (pattern matching): orders using the FREESHIP coupon for Laptops
SELECT COUNT(*) AS freeship_laptop_orders,
       ROUND(SUM(TotalPrice), 2) AS revenue
FROM orders
WHERE Product = 'Laptop'
  AND CouponCode LIKE 'FREE%';

-- Q7: GROUP BY: orders and revenue per product
SELECT Product,
       COUNT(*)                  AS orders,
       SUM(Quantity)             AS units_sold,
       ROUND(SUM(TotalPrice), 2) AS revenue,
       ROUND(AVG(UnitPrice), 2)  AS avg_unit_price
FROM orders
GROUP BY Product
ORDER BY revenue DESC;

-- Q8: GROUP BY: order status distribution with percentage share
SELECT OrderStatus,
       COUNT(*) AS orders,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM orders), 2) AS pct_of_orders
FROM orders
GROUP BY OrderStatus
ORDER BY orders DESC;

-- Q9: GROUP BY: average order value by payment method
SELECT PaymentMethod,
       COUNT(*)                  AS orders,
       ROUND(AVG(TotalPrice), 2) AS avg_order_value,
       ROUND(SUM(TotalPrice), 2) AS revenue
FROM orders
GROUP BY PaymentMethod
ORDER BY avg_order_value DESC;

-- Q10: Yearly revenue trend
-- (MySQL: YEAR(Date)   |  PostgreSQL: EXTRACT(YEAR FROM Date))
SELECT strftime('%Y', Date)      AS year,
       COUNT(*)                  AS orders,
       ROUND(SUM(TotalPrice), 2) AS revenue
FROM orders
GROUP BY year
ORDER BY year;

-- Q11: Monthly revenue for 2024
-- (MySQL: DATE_FORMAT(Date, '%Y-%m'))
SELECT strftime('%Y-%m', Date)   AS month,
       COUNT(*)                  AS orders,
       ROUND(SUM(TotalPrice), 2) AS revenue
FROM orders
WHERE strftime('%Y', Date) = '2024'
GROUP BY month
ORDER BY month;

-- Q12: Marketing channels: which ReferralSource brings the most revenue?
SELECT ReferralSource,
       COUNT(*)                  AS orders,
       ROUND(SUM(TotalPrice), 2) AS revenue,
       ROUND(AVG(TotalPrice), 2) AS avg_order_value
FROM orders
GROUP BY ReferralSource
ORDER BY revenue DESC;

-- Q13: Coupon impact: do coupons change order value?
SELECT CouponCode,
       COUNT(*)                  AS orders,
       ROUND(AVG(TotalPrice), 2) AS avg_order_value,
       ROUND(AVG(ItemsInCart), 2) AS avg_items_in_cart
FROM orders
GROUP BY CouponCode
ORDER BY orders DESC;

-- Q14: Net revenue: exclude Cancelled and Returned orders (WHERE ... NOT IN)
SELECT Product,
       COUNT(*)                  AS valid_orders,
       ROUND(SUM(TotalPrice), 2) AS net_revenue
FROM orders
WHERE OrderStatus NOT IN ('Cancelled', 'Returned')
GROUP BY Product
ORDER BY net_revenue DESC;

-- Q15: Percentage contribution of each product to total revenue
SELECT Product,
       ROUND(SUM(TotalPrice), 2) AS revenue,
       ROUND(100.0 * SUM(TotalPrice) / (SELECT SUM(TotalPrice) FROM orders), 2) AS pct_of_total_revenue
FROM orders
GROUP BY Product
ORDER BY pct_of_total_revenue DESC;

-- Q16: Cancellation + return rate per product (conditional aggregation)
SELECT Product,
       COUNT(*) AS orders,
       SUM(CASE WHEN OrderStatus IN ('Cancelled','Returned') THEN 1 ELSE 0 END) AS lost_orders,
       ROUND(100.0 * SUM(CASE WHEN OrderStatus IN ('Cancelled','Returned') THEN 1 ELSE 0 END) / COUNT(*), 2) AS lost_rate_pct
FROM orders
GROUP BY Product
ORDER BY lost_rate_pct DESC;

-- Q17: HAVING: products whose total revenue exceeds 180,000
SELECT Product,
       ROUND(SUM(TotalPrice), 2) AS revenue
FROM orders
GROUP BY Product
HAVING SUM(TotalPrice) > 180000
ORDER BY revenue DESC;

-- Q18: HAVING: repeat customers (more than one order)
SELECT CustomerID,
       COUNT(*)                  AS orders,
       ROUND(SUM(TotalPrice), 2) AS total_spent
FROM orders
GROUP BY CustomerID
HAVING COUNT(*) > 1
ORDER BY total_spent DESC;

-- Q19: Product x OrderStatus breakdown (GROUP BY on two columns)
SELECT Product, OrderStatus,
       COUNT(*) AS orders
FROM orders
GROUP BY Product, OrderStatus
ORDER BY Product, orders DESC;

-- Q20: Alias trap: 'revenue' cannot be used in WHERE (WHERE runs before SELECT),
-- so repeat the expression in HAVING. Delivered revenue per product above 35,000:
SELECT Product, ROUND(SUM(TotalPrice), 2) AS revenue
FROM orders
WHERE OrderStatus = 'Delivered'
GROUP BY Product
HAVING SUM(TotalPrice) > 35000
ORDER BY revenue DESC;
