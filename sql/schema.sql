-- Schema for the orders table (SQLite syntax; works in MySQL/PostgreSQL with minor type changes)
DROP TABLE IF EXISTS orders;
CREATE TABLE orders (
    OrderID         TEXT PRIMARY KEY,
    Date            TEXT,      -- stored as YYYY-MM-DD
    CustomerID      TEXT,
    Product         TEXT,
    Quantity        INTEGER,
    UnitPrice       REAL,
    ShippingAddress TEXT,
    PaymentMethod   TEXT,
    OrderStatus     TEXT,
    TrackingNumber  TEXT,
    ItemsInCart     INTEGER,
    CouponCode      TEXT,
    ReferralSource  TEXT,
    TotalPrice      REAL
);
