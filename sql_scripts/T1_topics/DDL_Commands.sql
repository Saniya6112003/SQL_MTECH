-- Topic: DDL Commands (Data Definition Language)
-- Covers: CREATE DATABASE / DROP DATABASE, data types in CREATE TABLE,
--         ALTER TABLE (ADD/MODIFY/DROP COLUMN), TRUNCATE TABLE, DROP TABLE
-- Unit 1 - SQL Fundamentals
-- Run 00_setup.sql first to create the company_hr schema.

-- ================================================================
-- CREATE DATABASE / DROP DATABASE
-- ================================================================

-- Example 1: CREATE DATABASE
CREATE DATABASE IF NOT EXISTS demo_db1;

-- Example 2: CREATE DATABASE
CREATE DATABASE IF NOT EXISTS demo_db2;

-- Confirm both were created
SHOW DATABASES LIKE 'demo_db%';

-- Example 1: DROP DATABASE
DROP DATABASE IF EXISTS demo_db1;

-- Example 2: DROP DATABASE
DROP DATABASE IF EXISTS demo_db2;

-- Back to the working schema used by the rest of the tutorials
USE company_hr;

-- ================================================================
-- CREATE TABLE with different data types (numeric, string, date/time)
-- ================================================================

-- Example 1: INT, VARCHAR, DECIMAL, DATE, CHAR
CREATE TABLE Products_Demo (
    product_id   INT,
    product_name VARCHAR(50),
    price        DECIMAL(8,2),
    launch_date  DATE,
    is_active    CHAR(1)
);
DESCRIBE Products_Demo;

-- Example 2: INT, VARCHAR, FLOAT, DATE, TEXT
CREATE TABLE Students_Demo (
    student_id   INT,
    student_name VARCHAR(50),
    dob          DATE,
    gpa          FLOAT,
    remarks      TEXT
);
DESCRIBE Students_Demo;

DROP TABLE Products_Demo;
DROP TABLE Students_Demo;

-- ================================================================
-- ALTER TABLE (ADD COLUMN, MODIFY COLUMN, DROP COLUMN)
-- ================================================================

CREATE TABLE Alter_Demo (id INT PRIMARY KEY, name VARCHAR(30));

-- ADD COLUMN
-- Example 1: add one column
ALTER TABLE Alter_Demo ADD COLUMN age INT;

-- Example 2: add another column with a default
ALTER TABLE Alter_Demo ADD COLUMN city VARCHAR(30) DEFAULT 'Chennai';
DESCRIBE Alter_Demo;

-- MODIFY COLUMN
-- Example 1: widen an existing column
ALTER TABLE Alter_Demo MODIFY COLUMN name VARCHAR(50);

-- Example 2: change a column's data type
ALTER TABLE Alter_Demo MODIFY COLUMN age SMALLINT;
DESCRIBE Alter_Demo;

-- DROP COLUMN
-- Example 1: drop an existing column
ALTER TABLE Alter_Demo DROP COLUMN city;

-- Example 2: add a temporary column, then drop it
ALTER TABLE Alter_Demo ADD COLUMN temp_col INT;
ALTER TABLE Alter_Demo DROP COLUMN temp_col;
DESCRIBE Alter_Demo;

DROP TABLE Alter_Demo;

-- ================================================================
-- TRUNCATE TABLE and DROP TABLE
-- TRUNCATE removes all rows but keeps the table structure.
-- DROP removes the structure and the data.
-- ================================================================

CREATE TABLE Truncate_Demo1 (id INT PRIMARY KEY, name VARCHAR(30), age INT);
INSERT INTO Truncate_Demo1 (id, name, age) VALUES (1, 'Test One', 20), (2, 'Test Two', 21);
SELECT * FROM Truncate_Demo1;

-- Example 1: TRUNCATE Truncate_Demo1
TRUNCATE TABLE Truncate_Demo1;
SELECT * FROM Truncate_Demo1;

-- Example 2: TRUNCATE a second table
CREATE TABLE Truncate_Demo2 (id INT PRIMARY KEY, note VARCHAR(30));
INSERT INTO Truncate_Demo2 VALUES (1, 'a'), (2, 'b');
TRUNCATE TABLE Truncate_Demo2;
SELECT * FROM Truncate_Demo2;

-- DROP TABLE
-- Example 1
DROP TABLE Truncate_Demo1;
-- Example 2
DROP TABLE Truncate_Demo2;
