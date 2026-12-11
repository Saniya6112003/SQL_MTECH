-- Topic: Types of Constraints
-- Covers: PRIMARY KEY, NOT NULL, UNIQUE, DEFAULT, CHECK, FOREIGN KEY
-- Unit 1 - SQL Fundamentals
-- Run 00_setup.sql first (FOREIGN KEY example 1 references the existing Departments table).
USE company_hr;

-- ================================================================
-- PRIMARY KEY
-- ================================================================

-- Example 1: single-column primary key
CREATE TABLE Demo_PK1 (id INT PRIMARY KEY, name VARCHAR(30));
DESCRIBE Demo_PK1;

-- Example 2: composite (multi-column) primary key
CREATE TABLE Demo_PK2 (order_id INT, product_id INT, qty INT, PRIMARY KEY (order_id, product_id));
DESCRIBE Demo_PK2;

-- ================================================================
-- NOT NULL
-- ================================================================

-- Example 1: one NOT NULL column
CREATE TABLE Demo_NotNull1 (id INT PRIMARY KEY, email VARCHAR(50) NOT NULL);
DESCRIBE Demo_NotNull1;

-- Example 2: multiple NOT NULL columns
CREATE TABLE Demo_NotNull2 (id INT PRIMARY KEY, phone VARCHAR(15) NOT NULL, city VARCHAR(30) NOT NULL);
DESCRIBE Demo_NotNull2;

-- ================================================================
-- UNIQUE
-- ================================================================

-- Example 1: single UNIQUE column
CREATE TABLE Demo_Unique1 (id INT PRIMARY KEY, ssn VARCHAR(15) UNIQUE);
DESCRIBE Demo_Unique1;

-- Example 2: multiple UNIQUE columns
CREATE TABLE Demo_Unique2 (id INT PRIMARY KEY, username VARCHAR(20) UNIQUE, email VARCHAR(50) UNIQUE);
DESCRIBE Demo_Unique2;

-- ================================================================
-- DEFAULT
-- ================================================================

-- Example 1: DEFAULT on a string column
CREATE TABLE Demo_Default1 (id INT PRIMARY KEY, status VARCHAR(10) DEFAULT 'Active');
INSERT INTO Demo_Default1 (id) VALUES (1);
SELECT * FROM Demo_Default1;

-- Example 2: DEFAULT on two columns of different types
CREATE TABLE Demo_Default2 (id INT PRIMARY KEY, country VARCHAR(30) DEFAULT 'India', joined_year INT DEFAULT 2026);
INSERT INTO Demo_Default2 (id) VALUES (1);
SELECT * FROM Demo_Default2;

-- ================================================================
-- CHECK
-- ================================================================

-- Example 1: CHECK with a lower bound
CREATE TABLE Demo_Check1 (id INT PRIMARY KEY, age INT CHECK (age >= 18));
DESCRIBE Demo_Check1;

-- Example 2: CHECK with a range (BETWEEN-style)
CREATE TABLE Demo_Check2 (id INT PRIMARY KEY, marks INT CHECK (marks BETWEEN 0 AND 100));
DESCRIBE Demo_Check2;

-- ================================================================
-- FOREIGN KEY
-- ================================================================

-- Example 1: FOREIGN KEY referencing the existing Departments table
CREATE TABLE Demo_FK1 (id INT PRIMARY KEY, emp_name VARCHAR(30), dept_id INT, FOREIGN KEY (dept_id) REFERENCES Departments(dept_id));
DESCRIBE Demo_FK1;

-- Example 2: FOREIGN KEY between two new parent/child tables
CREATE TABLE Demo_FK_Parent (cat_id INT PRIMARY KEY, cat_name VARCHAR(30));
CREATE TABLE Demo_FK_Child (item_id INT PRIMARY KEY, item_name VARCHAR(30), cat_id INT, FOREIGN KEY (cat_id) REFERENCES Demo_FK_Parent(cat_id));
DESCRIBE Demo_FK_Child;

-- ================================================================
-- Cleanup (children before parents)
-- ================================================================
DROP TABLE Demo_FK1;
DROP TABLE Demo_FK_Child;
DROP TABLE Demo_FK_Parent;
DROP TABLE Demo_Check2;
DROP TABLE Demo_Check1;
DROP TABLE Demo_Default2;
DROP TABLE Demo_Default1;
DROP TABLE Demo_Unique2;
DROP TABLE Demo_Unique1;
DROP TABLE Demo_NotNull2;
DROP TABLE Demo_NotNull1;
DROP TABLE Demo_PK2;
DROP TABLE Demo_PK1;
