-- Topic: SELECT Clause
-- Unit 1 - SQL Fundamentals
-- Run 00_setup.sql first to create the company_hr schema.
USE company_hr;

-- Example 1: SELECT all columns
SELECT * FROM Employees;

-- Example 2: SELECT specific columns (projection)
SELECT emp_id, emp_name, salary FROM Employees;

-- Bonus: computed/aliased column
SELECT emp_name, salary, salary*12 AS annual_salary FROM Employees;

-- Bonus: DISTINCT to remove duplicate values
SELECT DISTINCT dept_id FROM Employees;
