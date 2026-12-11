-- Topic: Compound Search Condition (AND, OR, NOT)
-- Unit 1 - SQL Fundamentals
-- Run 00_setup.sql first to create the company_hr schema.
USE company_hr;

-- ================================================================
-- AND
-- ================================================================
-- Example 1
SELECT emp_name, salary, dept_id FROM Employees WHERE dept_id = 10 AND salary > 55000;
-- Example 2
SELECT emp_name, gender, dept_id FROM Employees WHERE gender = 'F' AND dept_id = 20;

-- ================================================================
-- OR
-- ================================================================
-- Example 1
SELECT emp_name, dept_id FROM Employees WHERE dept_id = 30 OR dept_id = 40;
-- Example 2
SELECT emp_name, salary FROM Employees WHERE salary < 40000 OR salary > 85000;

-- ================================================================
-- NOT
-- ================================================================
-- Example 1
SELECT emp_name, dept_id FROM Employees WHERE NOT dept_id = 20;
-- Example 2
SELECT emp_name, commission FROM Employees WHERE NOT commission IS NULL;

-- ================================================================
-- Combined AND / OR with parentheses
-- ================================================================
-- Example 1
SELECT emp_name, dept_id, salary FROM Employees WHERE (dept_id = 10 OR dept_id = 20) AND salary > 50000;
-- Example 2
SELECT emp_name, gender, salary FROM Employees WHERE gender = 'M' AND (salary < 45000 OR salary > 60000);
