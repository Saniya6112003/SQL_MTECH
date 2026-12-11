-- Topic: DML Commands (Data Manipulation Language)
-- Covers: INSERT, UPDATE, DELETE
-- Uses a scratch table so the shared Employees/Departments data
-- (used by later tutorials) is left untouched.
-- Unit 1 - SQL Fundamentals
-- Run 00_setup.sql first to create the company_hr schema.
USE company_hr;

-- ================================================================
-- INSERT
-- ================================================================

CREATE TABLE DML_Demo (id INT PRIMARY KEY, name VARCHAR(30), salary DECIMAL(10,2));

-- Example 1: single-row insert
INSERT INTO DML_Demo (id, name, salary) VALUES (1, 'Aditi Rao', 45000.00);

-- Example 2: multi-row insert
INSERT INTO DML_Demo (id, name, salary) VALUES (2, 'Bala Krishnan', 52000.00), (3, 'Chitra Menon', 48000.00);

SELECT * FROM DML_Demo;

-- ================================================================
-- UPDATE
-- ================================================================

-- Example 1: update a single row
UPDATE DML_Demo SET salary = 47000.00 WHERE id = 1;
SELECT * FROM DML_Demo;

-- Example 2: update multiple rows matching a condition
UPDATE DML_Demo SET salary = salary + 2000 WHERE salary < 50000;
SELECT * FROM DML_Demo;

UPDATE EMployees SET salary = 1000000 WHERE  emp_id = 108

Select * from EMployees where emp_id = 108

-- ================================================================
-- DELETE
-- ================================================================

-- Example 1: delete one specific row
DELETE FROM DML_Demo WHERE id = 3;
SELECT * FROM DML_Demo;

-- Example 2: delete rows matching a condition
INSERT INTO DML_Demo (id, name, salary) VALUES (4, 'Deepak Iyer', 30000.00);
DELETE FROM DML_Demo WHERE salary < 40000;
SELECT * FROM DML_Demo;

-- Cleanup
DROP TABLE DML_Demo;
