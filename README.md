# SQL Data Analysis: E-commerce Orders

**DecodeLabs | Data Analytics Internship | Project 3 (Batch 2026)**

Using SQL to turn 1,200 raw e-commerce orders into business answers: filtering with `WHERE`, bucketing with `GROUP BY`, summarising with `COUNT / SUM / AVG`, sorting with `ORDER BY`, and filtering groups with `HAVING`.

## Objective
Write structured SQL queries to extract insights from a dataset, covering `SELECT`, `WHERE`, `ORDER BY`, `GROUP BY` and basic aggregations.

## Dataset
`data/cleaned_dataset.csv`: 1,200 orders, Jan 2023 to Jun 2025, no missing values.

| Column | Description |
|---|---|
| OrderID | Unique order id (primary key) |
| Date | Order date (YYYY-MM-DD) |
| CustomerID | Customer id (1,189 unique) |
| Product | Chair, Desk, Laptop, Monitor, Phone, Printer, Tablet |
| Quantity, UnitPrice | Units ordered and price per unit |
| ShippingAddress, TrackingNumber | Delivery details |
| PaymentMethod | Online, Cash, Credit Card, Debit Card, Gift Card |
| OrderStatus | Cancelled, Returned, Pending, Shipped, Delivered |
| ItemsInCart | Items in the cart at checkout |
| CouponCode | FREESHIP, SAVE10, WINTER15, No Coupon |
| ReferralSource | Instagram, Email, Google, Facebook, Referral |
| TotalPrice | Quantity x UnitPrice (verified: 0 mismatches) |

## Tools
SQLite (any SQL engine works; MySQL/PostgreSQL date-function equivalents are noted in the comments), Python + pandas to load the data and export results.

## Repository structure
```
├── README.md
├── run_queries.py        # builds the DB, runs all queries, exports results
├── requirements.txt
├── data/cleaned_dataset.csv
├── sql/
│   ├── schema.sql        # CREATE TABLE orders
│   └── queries.sql       # 20 commented queries (Q1-Q20)
└── results/
    ├── all_results.md    # every query + its output
    └── q1.csv ... q20.csv
```

## How to run
**Option A: one command**
```bash
pip install -r requirements.txt
python run_queries.py
```
**Option B: manually** (DB Browser for SQLite, MySQL Workbench, etc.): run `sql/schema.sql`, import `data/cleaned_dataset.csv` into the `orders` table, then run `sql/queries.sql`.

## Queries at a glance
| # | Skill demonstrated | Business question |
|---|---|---|
| Q1-Q3 | `SELECT`, `COUNT`, `SUM`, `AVG` | Dataset size and overall KPIs |
| Q4-Q6 | `WHERE`, `AND`, `LIKE` | High-value delivered orders, FREESHIP laptop orders |
| Q5 | `ORDER BY ... LIMIT` | Top 10 largest orders |
| Q7-Q9 | `GROUP BY` + aggregates | Revenue by product, status mix, AOV by payment method |
| Q10-Q11 | `GROUP BY` on dates | Yearly and monthly revenue trend |
| Q12-Q13 | `GROUP BY` | Marketing channel and coupon performance |
| Q14 | `WHERE ... NOT IN` | Net revenue excluding cancelled/returned orders |
| Q15 | Subquery | % contribution of each product to revenue |
| Q16 | `CASE WHEN` inside `SUM` | Cancellation + return rate per product |
| Q17-Q18, Q20 | `HAVING` | Top products, repeat customers, alias-trap demo |
| Q19 | Multi-column `GROUP BY` | Product x status breakdown |

## Key insights
1. **Scale:** 1,200 orders from 1,189 customers generated **$1,264,761.96** gross revenue, with an average order value of **$1,053.97**.
2. **Top products:** Chair ($195.6K) and Printer ($195.6K) each contribute about **15.5%** of revenue; Phone is lowest at **12.0%**.
3. **Order leakage is high:** **497 of 1,200 orders (41.4%)** were Cancelled or Returned. Monitor (43.6%) and Tablet (43.0%) have the highest loss rates.
4. **Net revenue changes the ranking:** after excluding cancelled/returned orders, Printer ($121.0K) and Chair ($120.3K) lead, and Phone is last ($94.5K).
5. **Trend:** revenue fell from $552.6K (2023, 510 orders) to $480.2K (2024, 459 orders). 2025 covers only Jan-Jun ($231.9K). June 2024 was the strongest month ($68.1K from 53 orders).
6. **Channels:** Instagram brings the most revenue ($275.3K), while Facebook has the highest average order value ($1,098).
7. **Payment:** Credit Card orders have the highest average value ($1,127.55); Debit Card the lowest ($1,001.56).
8. **Coupons barely change basket value:** average order value ranges only from $1,036 to $1,070 across coupon types, so discounts are not visibly lifting spend.
9. **Almost no repeat buyers:** only 11 customers placed more than one order, so retention is a clear opportunity.

> Note: order statuses are spread almost evenly (about 20% each), which suggests the data may be synthetic. Treat the findings as a demonstration of SQL technique rather than real-world conclusions.

## What I learned
- SQL executes `FROM -> WHERE -> GROUP BY -> HAVING -> SELECT -> ORDER BY`, so aliases cannot be used in `WHERE` (see Q20).
- `WHERE` filters rows, `HAVING` filters groups.
- `SUM` and `AVG` ignore NULLs, `COUNT(*)` counts every row.

## Author
**[sahil misal]** | Data Analytics Intern, DecodeLabs (Batch 2026)
[LinkedIn]((https://www.linkedin.com/in/sahilmisal/)) | [GitHub](https://github.com/sahilmisal091/)
