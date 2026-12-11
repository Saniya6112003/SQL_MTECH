-- Topic: LIMIT
-- Unit 1 - SQL Fundamentals
-- Run 00_setup.sql first to create the company_hr schema.
USE company_hr;

-- ================================================================
-- Restrict rows returned
-- ================================================================
-- Example 1
SELECT emp_name, salary FROM Employees ORDER BY salary DESC LIMIT 3;
-- Example 2
SELECT emp_name, hire_date FROM Employees ORDER BY hire_date ASC LIMIT 5;

-- ================================================================
-- LIMIT with OFFSET (pagination)
--OFFSET tells SQL how many rows to skip, and LIMIT tells it how many to return.
-- ================================================================
-- Example 1
SELECT emp_name, salary FROM Employees ORDER BY salary DESC LIMIT 3 OFFSET 3;
-- Example 2
SELECT emp_name, emp_id FROM Employees ORDER BY emp_id LIMIT 4 OFFSET 2;
