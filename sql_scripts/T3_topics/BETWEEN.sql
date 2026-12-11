-- Topic: SELECT with Predicates - BETWEEN
-- Unit 1 - SQL Fundamentals
-- Run 00_setup.sql first to create the company_hr schema.
USE company_hr;

-- Example 1: numeric range - salary filter, both are inclusive
SELECT emp_name, salary FROM Employees WHERE salary BETWEEN 45000 AND 65000;

-- Example 2: date range - hire_date filter
SELECT emp_name, hire_date FROM Employees WHERE hire_date BETWEEN '2020-01-01' AND '2022-12-31';
