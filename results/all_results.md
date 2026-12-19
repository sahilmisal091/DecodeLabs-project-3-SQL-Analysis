### Q1: Dataset size (sanity check after import)

```sql
SELECT COUNT(*) AS total_orders
FROM orders;
```

| total_orders   |
|:---------------|
| 1200           |

### Q2: Preview the first 5 rows

```sql
SELECT OrderID, Date, Product, Quantity, UnitPrice, OrderStatus, TotalPrice
FROM orders
LIMIT 5;
```

| OrderID   | Date       | Product   | Quantity   | UnitPrice   | OrderStatus   | TotalPrice   |
|:----------|:-----------|:----------|:-----------|:------------|:--------------|:-------------|
| ORD200000 | 2023-01-04 | Monitor   | 5          | 570.62      | Shipped       | 2,853.10     |
| ORD200001 | 2024-08-23 | Phone     | 2          | 151.35      | Shipped       | 302.70       |
| ORD200002 | 2024-02-27 | Tablet    | 5          | 550.68      | Cancelled     | 2,753.40     |
| ORD200003 | 2023-10-15 | Chair     | 1          | 273.19      | Returned      | 273.19       |
| ORD200004 | 2025-05-08 | Printer   | 4          | 626.01      | Delivered     | 2,504.04     |

### Q3: Overall business KPIs (COUNT, SUM, AVG)

```sql
SELECT COUNT(*)                     AS total_orders,
       COUNT(DISTINCT CustomerID)   AS unique_customers,
       ROUND(SUM(TotalPrice), 2)    AS gross_revenue,
       ROUND(AVG(TotalPrice), 2)    AS avg_order_value
FROM orders;
```

| total_orders   | unique_customers   | gross_revenue   | avg_order_value   |
|:---------------|:-------------------|:----------------|:------------------|
| 1200           | 1189               | 1,264,761.96    | 1,053.97          |

### Q4: WHERE (comparison + equality): high-value delivered orders

```sql
SELECT OrderID, Date, Product, Quantity, TotalPrice
FROM orders
WHERE OrderStatus = 'Delivered'
  AND TotalPrice > 3000
ORDER BY TotalPrice DESC;
```

| OrderID   | Date       | Product   | Quantity   | TotalPrice   |
|:----------|:-----------|:----------|:-----------|:-------------|
| ORD200789 | 2023-08-17 | Tablet    | 5          | 3,456.40     |
| ORD200632 | 2023-05-02 | Laptop    | 5          | 3,390.80     |
| ORD201065 | 2023-10-30 | Printer   | 5          | 3,334.00     |
| ORD200361 | 2024-06-29 | Printer   | 5          | 3,299.25     |
| ORD200837 | 2025-06-14 | Chair     | 5          | 3,277.75     |
| ORD201079 | 2024-06-20 | Phone     | 5          | 3,170.00     |

### Q5: ORDER BY + LIMIT: Top 10 largest orders

```sql
SELECT OrderID, Date, Product, Quantity, OrderStatus, TotalPrice
FROM orders
ORDER BY TotalPrice DESC
LIMIT 10;
```

| OrderID   | Date       | Product   | Quantity   | OrderStatus   | TotalPrice   |
|:----------|:-----------|:----------|:-----------|:--------------|:-------------|
| ORD200789 | 2023-08-17 | Tablet    | 5          | Delivered     | 3,456.40     |
| ORD201122 | 2023-06-07 | Monitor   | 5          | Returned      | 3,390.95     |
| ORD200632 | 2023-05-02 | Laptop    | 5          | Delivered     | 3,390.80     |
| ORD200469 | 2023-11-26 | Chair     | 5          | Cancelled     | 3,384.90     |
| ORD200328 | 2023-02-28 | Tablet    | 5          | Cancelled     | 3,370.20     |
| ORD200107 | 2023-03-27 | Printer   | 5          | Shipped       | 3,353.75     |
| ORD200326 | 2024-07-01 | Laptop    | 5          | Returned      | 3,352.40     |
| ORD201065 | 2023-10-30 | Printer   | 5          | Delivered     | 3,334.00     |
| ORD201031 | 2023-02-28 | Phone     | 5          | Pending       | 3,322.55     |
| ORD200463 | 2023-05-26 | Laptop    | 5          | Shipped       | 3,313.90     |

### Q6: WHERE with LIKE (pattern matching): orders using the FREESHIP coupon for Laptops

```sql
SELECT COUNT(*) AS freeship_laptop_orders,
       ROUND(SUM(TotalPrice), 2) AS revenue
FROM orders
WHERE Product = 'Laptop'
  AND CouponCode LIKE 'FREE%';
```

| freeship_laptop_orders   | revenue   |
|:-------------------------|:----------|
| 45                       | 53,433.53 |

### Q7: GROUP BY: orders and revenue per product

```sql
SELECT Product,
       COUNT(*)                  AS orders,
       SUM(Quantity)             AS units_sold,
       ROUND(SUM(TotalPrice), 2) AS revenue,
       ROUND(AVG(UnitPrice), 2)  AS avg_unit_price
FROM orders
GROUP BY Product
ORDER BY revenue DESC;
```

| Product   | orders   | units_sold   | revenue    | avg_unit_price   |
|:----------|:---------|:-------------|:-----------|:-----------------|
| Chair     | 178      | 562          | 195,620.11 | 355.66           |
| Printer   | 181      | 542          | 195,612.61 | 351.71           |
| Laptop    | 173      | 535          | 192,126.56 | 357.71           |
| Tablet    | 179      | 497          | 186,568.95 | 367.68           |
| Monitor   | 163      | 480          | 175,651.41 | 358.66           |
| Desk      | 170      | 508          | 167,459.93 | 329.61           |
| Phone     | 156      | 411          | 151,722.39 | 375.22           |

### Q8: GROUP BY: order status distribution with percentage share

```sql
SELECT OrderStatus,
       COUNT(*) AS orders,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM orders), 2) AS pct_of_orders
FROM orders
GROUP BY OrderStatus
ORDER BY orders DESC;
```

| OrderStatus   | orders   | pct_of_orders   |
|:--------------|:---------|:----------------|
| Cancelled     | 250      | 20.83           |
| Returned      | 247      | 20.58           |
| Pending       | 237      | 19.75           |
| Shipped       | 235      | 19.58           |
| Delivered     | 231      | 19.25           |

### Q9: GROUP BY: average order value by payment method

```sql
SELECT PaymentMethod,
       COUNT(*)                  AS orders,
       ROUND(AVG(TotalPrice), 2) AS avg_order_value,
       ROUND(SUM(TotalPrice), 2) AS revenue
FROM orders
GROUP BY PaymentMethod
ORDER BY avg_order_value DESC;
```

| PaymentMethod   | orders   | avg_order_value   | revenue    |
|:----------------|:---------|:------------------|:-----------|
| Credit Card     | 234      | 1,127.55          | 263,847.63 |
| Gift Card       | 230      | 1,070.97          | 246,323.92 |
| Cash            | 246      | 1,056.04          | 259,786.29 |
| Online          | 258      | 1,017.22          | 262,442.94 |
| Debit Card      | 232      | 1,001.56          | 232,361.18 |

### Q10: Yearly revenue trend

```sql
-- (MySQL: YEAR(Date)   |  PostgreSQL: EXTRACT(YEAR FROM Date))
SELECT strftime('%Y', Date)      AS year,
       COUNT(*)                  AS orders,
       ROUND(SUM(TotalPrice), 2) AS revenue
FROM orders
GROUP BY year
ORDER BY year;
```

| year   | orders   | revenue    |
|:-------|:---------|:-----------|
| 2023   | 510      | 552,643.24 |
| 2024   | 459      | 480,235.87 |
| 2025   | 231      | 231,882.85 |

### Q11: Monthly revenue for 2024

```sql
-- (MySQL: DATE_FORMAT(Date, '%Y-%m'))
SELECT strftime('%Y-%m', Date)   AS month,
       COUNT(*)                  AS orders,
       ROUND(SUM(TotalPrice), 2) AS revenue
FROM orders
WHERE strftime('%Y', Date) = '2024'
GROUP BY month
ORDER BY month;
```

| month   | orders   | revenue   |
|:--------|:---------|:----------|
| 2024-01 | 32       | 38,528.08 |
| 2024-02 | 32       | 36,909.57 |
| 2024-03 | 36       | 36,030.90 |
| 2024-04 | 50       | 49,613.14 |
| 2024-05 | 34       | 27,909.11 |
| 2024-06 | 53       | 68,068.54 |
| 2024-07 | 43       | 42,963.98 |
| 2024-08 | 28       | 31,991.07 |
| 2024-09 | 44       | 39,794.98 |
| 2024-10 | 31       | 37,226.97 |
| 2024-11 | 35       | 32,413.76 |
| 2024-12 | 41       | 38,785.77 |

### Q12: Marketing channels: which ReferralSource brings the most revenue?

```sql
SELECT ReferralSource,
       COUNT(*)                  AS orders,
       ROUND(SUM(TotalPrice), 2) AS revenue,
       ROUND(AVG(TotalPrice), 2) AS avg_order_value
FROM orders
GROUP BY ReferralSource
ORDER BY revenue DESC;
```

| ReferralSource   | orders   | revenue    | avg_order_value   |
|:-----------------|:---------|:-----------|:------------------|
| Instagram        | 259      | 275,285.45 | 1,062.88          |
| Email            | 250      | 261,808.55 | 1,047.23          |
| Google           | 241      | 250,441.48 | 1,039.18          |
| Facebook         | 228      | 250,410.90 | 1,098.29          |
| Referral         | 222      | 226,815.58 | 1,021.69          |

### Q13: Coupon impact: do coupons change order value?

```sql
SELECT CouponCode,
       COUNT(*)                  AS orders,
       ROUND(AVG(TotalPrice), 2) AS avg_order_value,
       ROUND(AVG(ItemsInCart), 2) AS avg_items_in_cart
FROM orders
GROUP BY CouponCode
ORDER BY orders DESC;
```

| CouponCode   | orders   | avg_order_value   | avg_items_in_cart   |
|:-------------|:---------|:------------------|:--------------------|
| FREESHIP     | 313      | 1,070.41          | 5.53                |
| No Coupon    | 309      | 1,043.37          | 5.56                |
| WINTER15     | 292      | 1,035.90          | 5.38                |
| SAVE10       | 286      | 1,065.87          | 5.46                |

### Q14: Net revenue: exclude Cancelled and Returned orders (WHERE ... NOT IN)

```sql
SELECT Product,
       COUNT(*)                  AS valid_orders,
       ROUND(SUM(TotalPrice), 2) AS net_revenue
FROM orders
WHERE OrderStatus NOT IN ('Cancelled', 'Returned')
GROUP BY Product
ORDER BY net_revenue DESC;
```

| Product   | valid_orders   | net_revenue   |
|:----------|:---------------|:--------------|
| Printer   | 108            | 120,998.36    |
| Chair     | 105            | 120,320.97    |
| Laptop    | 99             | 108,710.54    |
| Tablet    | 102            | 103,413.13    |
| Desk      | 103            | 99,040.75     |
| Monitor   | 92             | 98,069.37     |
| Phone     | 94             | 94,534.93     |

### Q15: Percentage contribution of each product to total revenue

```sql
SELECT Product,
       ROUND(SUM(TotalPrice), 2) AS revenue,
       ROUND(100.0 * SUM(TotalPrice) / (SELECT SUM(TotalPrice) FROM orders), 2) AS pct_of_total_revenue
FROM orders
GROUP BY Product
ORDER BY pct_of_total_revenue DESC;
```

| Product   | revenue    | pct_of_total_revenue   |
|:----------|:-----------|:-----------------------|
| Printer   | 195,612.61 | 15.47                  |
| Chair     | 195,620.11 | 15.47                  |
| Laptop    | 192,126.56 | 15.19                  |
| Tablet    | 186,568.95 | 14.75                  |
| Monitor   | 175,651.41 | 13.89                  |
| Desk      | 167,459.93 | 13.24                  |
| Phone     | 151,722.39 | 12.00                  |

### Q16: Cancellation + return rate per product (conditional aggregation)

```sql
SELECT Product,
       COUNT(*) AS orders,
       SUM(CASE WHEN OrderStatus IN ('Cancelled','Returned') THEN 1 ELSE 0 END) AS lost_orders,
       ROUND(100.0 * SUM(CASE WHEN OrderStatus IN ('Cancelled','Returned') THEN 1 ELSE 0 END) / COUNT(*), 2) AS lost_rate_pct
FROM orders
GROUP BY Product
ORDER BY lost_rate_pct DESC;
```

| Product   | orders   | lost_orders   | lost_rate_pct   |
|:----------|:---------|:--------------|:----------------|
| Monitor   | 163      | 71            | 43.56           |
| Tablet    | 179      | 77            | 43.02           |
| Laptop    | 173      | 74            | 42.77           |
| Chair     | 178      | 73            | 41.01           |
| Printer   | 181      | 73            | 40.33           |
| Phone     | 156      | 62            | 39.74           |
| Desk      | 170      | 67            | 39.41           |

### Q17: HAVING: products whose total revenue exceeds 180,000

```sql
SELECT Product,
       ROUND(SUM(TotalPrice), 2) AS revenue
FROM orders
GROUP BY Product
HAVING SUM(TotalPrice) > 180000
ORDER BY revenue DESC;
```

| Product   | revenue    |
|:----------|:-----------|
| Chair     | 195,620.11 |
| Printer   | 195,612.61 |
| Laptop    | 192,126.56 |
| Tablet    | 186,568.95 |

### Q18: HAVING: repeat customers (more than one order)

```sql
SELECT CustomerID,
       COUNT(*)                  AS orders,
       ROUND(SUM(TotalPrice), 2) AS total_spent
FROM orders
GROUP BY CustomerID
HAVING COUNT(*) > 1
ORDER BY total_spent DESC;
```

| CustomerID   | orders   | total_spent   |
|:-------------|:---------|:--------------|
| C38840       | 2        | 5,723.23      |
| C97593       | 2        | 2,855.22      |
| C98474       | 2        | 2,175.34      |
| C70659       | 2        | 1,853.96      |
| C94569       | 2        | 1,675.35      |
| C46651       | 2        | 1,360.89      |
| C35852       | 2        | 1,248.39      |
| C14847       | 2        | 1,097.81      |
| C91155       | 2        | 704.82        |
| C21191       | 2        | 647.77        |
| C56969       | 2        | 193.00        |

### Q19: Product x OrderStatus breakdown (GROUP BY on two columns)

```sql
SELECT Product, OrderStatus,
       COUNT(*) AS orders
FROM orders
GROUP BY Product, OrderStatus
ORDER BY Product, orders DESC;
```

| Product   | OrderStatus   | orders   |
|:----------|:--------------|:---------|
| Chair     | Cancelled     | 45       |
| Chair     | Pending       | 41       |
| Chair     | Delivered     | 33       |
| Chair     | Shipped       | 31       |
| Chair     | Returned      | 28       |
| Desk      | Pending       | 38       |
| Desk      | Cancelled     | 35       |
| Desk      | Shipped       | 33       |
| Desk      | Returned      | 32       |
| Desk      | Delivered     | 32       |
| Laptop    | Delivered     | 40       |
| Laptop    | Returned      | 39       |
| Laptop    | Cancelled     | 35       |
| Laptop    | Pending       | 30       |
| Laptop    | Shipped       | 29       |
| Monitor   | Returned      | 36       |
| Monitor   | Cancelled     | 35       |
| Monitor   | Shipped       | 32       |
| Monitor   | Delivered     | 31       |
| Monitor   | Pending       | 29       |
| Phone     | Delivered     | 38       |
| Phone     | Returned      | 31       |
| Phone     | Cancelled     | 31       |
| Phone     | Shipped       | 28       |
| Phone     | Pending       | 28       |
| Printer   | Shipped       | 42       |
| Printer   | Returned      | 38       |
| Printer   | Pending       | 37       |
| Printer   | Cancelled     | 35       |
| Printer   | Delivered     | 29       |
| Tablet    | Returned      | 43       |
| Tablet    | Shipped       | 40       |
| Tablet    | Pending       | 34       |
| Tablet    | Cancelled     | 34       |
| Tablet    | Delivered     | 28       |

### Q20: Alias trap: 'revenue' cannot be used in WHERE (WHERE runs before SELECT),

```sql
-- so repeat the expression in HAVING. Delivered revenue per product above 35,000:
SELECT Product, ROUND(SUM(TotalPrice), 2) AS revenue
FROM orders
WHERE OrderStatus = 'Delivered'
GROUP BY Product
HAVING SUM(TotalPrice) > 35000
ORDER BY revenue DESC;
```

| Product   | revenue   |
|:----------|:----------|
| Laptop    | 40,714.43 |
| Phone     | 40,345.41 |
| Printer   | 38,054.73 |
| Monitor   | 35,999.62 |
