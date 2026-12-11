-- Topic: SELECT with Predicates - IN
-- Unit 1 - SQL Fundamentals
-- Run 00_setup.sql first to create the company_hr schema.
USE company_hr;

-- Example 1: match against a list of department ids
SELECT emp_name, dept_id FROM Employees WHERE dept_id IN (10, 30, 50);

-- Example 2: match against a list of locations
SELECT dept_name, location FROM Departments WHERE location IN ('Chennai', 'Mumbai');
