/* ============================================================
   SALES INSIGHTS MINI PROJECT
   File: sales_insights_project.sql

   Includes:
     - Schema: customers, products, orders, order_items
     - Sample data
     - Analytical queries:
         Q1: Monthly revenue
         Q2: Top 5 customers by revenue
         Q3: Product profit & profit margin + ranking
         Q4: Region-wise revenue & average order value
   ============================================================ */

-- 0. Cleanup (for re-runs)
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS products;

-- 1. Tables
CREATE TABLE customers (
    customer_id   INT PRIMARY KEY,
    customer_name VARCHAR(100),
    region        VARCHAR(50)
);

CREATE TABLE products (
    product_id         INT PRIMARY KEY,
    product_name       VARCHAR(100),
    category           VARCHAR(50),
    cost_of_goods_sold DECIMAL(10,2)   -- unit cost
);

CREATE TABLE orders (
    order_id    INT PRIMARY KEY,
    customer_id INT,
    order_date  DATE,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY,
    order_id      INT,
    product_id    INT,
    quantity      INT,
    unit_price    DECIMAL(10,2),       -- selling price per unit
    FOREIGN KEY (order_id)  REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- 2. Sample data
INSERT INTO customers (customer_id, customer_name, region) VALUES
(1, 'Rahul',  'North'),
(2, 'Anita',  'South'),
(3, 'Vikram', 'East'),
(4, 'Sara',   'West');

INSERT INTO products (product_id, product_name, category, cost_of_goods_sold) VALUES
(1, 'Mouse',      'Accessories', 200.00),
(2, 'Keyboard',   'Accessories', 400.00),
(3, 'Monitor',    'Displays',   4500.00),
(4, 'Headphones', 'Audio',       800.00),
(5, 'Laptop',     'Computers', 35000.00);

INSERT INTO orders (order_id, customer_id, order_date) VALUES
(101, 1, '2025-01-05'),
(102, 2, '2025-01-10'),
(103, 1, '2025-02-02'),
(104, 3, '2025-02-15'),
(105, 4, '2025-03-01');

INSERT INTO order_items (order_item_id, order_id, product_id, quantity, unit_price) VALUES
(1, 101, 1, 3, 350.00),
(2, 101, 2, 1, 650.00),
(3, 102, 5, 1, 52000.00),
(4, 103, 3, 2, 6800.00),
(5, 103, 1, 1, 320.00),
(6, 104, 4, 4, 1200.00),
(7, 105, 5, 1, 50000.00),
(8, 105, 2, 2, 700.00);

/* ============================================================
   Q1: Monthly Revenue
   ============================================================ */
SELECT
    DATE_FORMAT(o.order_date, '%Y-%m') AS year_month,
    SUM(oi.quantity * oi.unit_price)   AS total_revenue
FROM
    orders o
JOIN
    order_items oi ON o.order_id = oi.order_id
GROUP BY
    DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY
    year_month;

/* ============================================================
   Q2: Top 5 Customers by Revenue
   ============================================================ */
SELECT
    c.customer_id,
    c.customer_name,
    c.region,
    SUM(oi.quantity * oi.unit_price) AS total_revenue
FROM
    customers c
JOIN
    orders o       ON c.customer_id = o.customer_id
JOIN
    order_items oi ON o.order_id    = oi.order_id
GROUP BY
    c.customer_id, c.customer_name, c.region
ORDER BY
    total_revenue DESC
LIMIT 5;

/* ============================================================
   Q3: Product Profit & Profit Margin + Ranking
   ============================================================ */
SELECT
    p.product_id,
    p.product_name,
    p.category,
    SUM(oi.quantity * oi.unit_price)            AS total_revenue,
    SUM(oi.quantity * p.cost_of_goods_sold)     AS total_cogs,
    SUM(oi.quantity * oi.unit_price)
      - SUM(oi.quantity * p.cost_of_goods_sold) AS total_profit,
    CASE
        WHEN SUM(oi.quantity * oi.unit_price) = 0 THEN 0
        ELSE (
            (SUM(oi.quantity * oi.unit_price)
             - SUM(oi.quantity * p.cost_of_goods_sold))
            / SUM(oi.quantity * oi.unit_price)
        )
    END                                         AS profit_margin,
    RANK() OVER (
        ORDER BY
            CASE
                WHEN SUM(oi.quantity * oi.unit_price) = 0 THEN 0
                ELSE (
                    (SUM(oi.quantity * oi.unit_price)
                     - SUM(oi.quantity * p.cost_of_goods_sold))
                    / SUM(oi.quantity * oi.unit_price)
                )
            END DESC
    )                                           AS margin_rank
FROM
    products p
JOIN
    order_items oi ON p.product_id = oi.product_id
JOIN
    orders o       ON o.order_id   = oi.order_id
GROUP BY
    p.product_id, p.product_name, p.category
ORDER BY
    profit_margin DESC;

/* ============================================================
   Q4: Region-wise Revenue & Average Order Value
   ============================================================ */
WITH order_totals AS (
    SELECT
        o.order_id,
        c.region,
        SUM(oi.quantity * oi.unit_price) AS order_value
    FROM
        orders o
    JOIN
        customers c ON c.customer_id = o.customer_id
    JOIN
        order_items oi ON o.order_id = oi.order_id
    GROUP BY
        o.order_id, c.region
)
SELECT
    region,
    SUM(order_value) AS total_revenue,
    AVG(order_value) AS avg_order_value,
    COUNT(order_id)  AS number_of_orders
FROM
    order_totals
GROUP BY
    region
ORDER BY
    total_revenue DESC;
