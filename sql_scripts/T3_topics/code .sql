-- ============================================================
-- Topic: Creating Two Tables and Joining Them
-- Schema: Shop (Customers, Orders)
-- Self-contained: creates its own database, does not touch company_hr.
-- ============================================================

DROP DATABASE IF EXISTS shop_demo;
CREATE DATABASE shop_demo;
USE shop_demo;

-- ---------------------------------------------
-- Table 1: Customers
-- ---------------------------------------------
CREATE TABLE Customers (
    customer_id   INT PRIMARY KEY,
    customer_name VARCHAR(50) NOT NULL,
    city          VARCHAR(50)
);

-- ---------------------------------------------
-- Table 2: Orders (customer_id links to Customers)
-- ---------------------------------------------
CREATE TABLE Orders (
    order_id     INT PRIMARY KEY,
    order_date   DATE NOT NULL,
    amount       DECIMAL(10,2) CHECK (amount > 0),
    customer_id  INT,                          -- NULL allowed = walk-in order
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
);

-- ---------------------------------------------
-- Sample data
-- ---------------------------------------------
INSERT INTO Customers VALUES
(1, 'Asha',   'Chennai'),
(2, 'Rahul',  'Mumbai'),
(3, 'Priya',  'Pune'),
(4, 'Vikram', 'Delhi'),
(5, 'Neha',   'Chennai');        -- Neha has placed no orders

INSERT INTO Orders VALUES
(101, '2026-01-05', 2500.00, 1),
(102, '2026-01-12',  800.00, 2),
(103, '2026-02-03', 1200.00, 1),
(104, '2026-02-18', 4500.00, 3),
(105, '2026-03-01',  650.00, 4),
(106, '2026-03-09', 3000.00, 2),
(107, '2026-03-15',  999.00, NULL);  -- walk-in order, no customer

SELECT * FROM Customers;
SELECT * FROM Orders;

-- ============================================================
-- 1. INNER JOIN : only rows that match in BOTH tables
--    (Neha and order 107 are excluded)
-- ============================================================
SELECT c.customer_id, c.customer_name, o.order_id, o.order_date, o.amount
FROM Customers c
INNER JOIN Orders o ON c.customer_id = o.customer_id;

-- ============================================================
-- 2. LEFT JOIN : all customers, plus their orders if any
--    (Neha appears with NULL order columns)
-- ============================================================
SELECT c.customer_name, o.order_id, o.amount
FROM Customers c
LEFT JOIN Orders o ON c.customer_id = o.customer_id;

-- LEFT JOIN + IS NULL : customers who have never ordered
SELECT c.customer_name
FROM Customers c
LEFT JOIN Orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;

-- ============================================================
-- 3. RIGHT JOIN : all orders, plus customer if any
--    (order 107 appears with NULL customer_name)
-- ============================================================
SELECT o.order_id, o.amount, c.customer_name
FROM Customers c
RIGHT JOIN Orders o ON c.customer_id = o.customer_id;

-- ============================================================
-- 4. FULL OUTER JOIN : everything from both sides
--    MySQL has no FULL OUTER JOIN, so combine LEFT and RIGHT with UNION
-- ============================================================
SELECT c.customer_name, o.order_id, o.amount
FROM Customers c
LEFT JOIN Orders o ON c.customer_id = o.customer_id
UNION
SELECT c.customer_name, o.order_id, o.amount
FROM Customers c
RIGHT JOIN Orders o ON c.customer_id = o.customer_id;

-- ============================================================
-- 5. CROSS JOIN : every customer paired with every order (5 x 7 = 35 rows)
-- ============================================================
SELECT c.customer_name, o.order_id
FROM Customers c
CROSS JOIN Orders o;

-- ============================================================
-- 6. JOIN with GROUP BY : total spent per customer
-- ============================================================
SELECT c.customer_name,
       COUNT(o.order_id)          AS total_orders,
       COALESCE(SUM(o.amount), 0) AS total_spent
FROM Customers c
LEFT JOIN Orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
ORDER BY total_spent DESC;
