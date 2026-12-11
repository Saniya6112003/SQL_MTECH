-- Topic: WHERE Clause
-- Unit 1 - SQL Fundamentals
-- Run 00_setup.sql first to create the company_hr schema.
USE company_hr;

-- Example 1: WHERE with an equality condition
SELECT emp_name, dept_id FROM Employees WHERE dept_id = 20;

-- Example 2: WHERE with a comparison operator
SELECT emp_name, salary FROM Employees WHERE salary > 60000;
