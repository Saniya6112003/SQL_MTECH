-- Topic: Operators with WHERE Clause (=, <>, >, <, >=, <=)
-- Unit 1 - SQL Fundamentals
-- Run 00_setup.sql first to create the company_hr schema.
USE company_hr;

-- ================================================================
-- Equality operator (=)
-- ================================================================
-- Example 1
SELECT emp_name, dept_id FROM Employees WHERE dept_id = 20;
-- Example 2
SELECT emp_name, salary FROM Employees WHERE salary = 40000;

-- ================================================================
-- Not-equal operator (<>)
-- ================================================================
-- Example 1
SELECT emp_name, dept_id FROM Employees WHERE dept_id <> 20;
-- Example 2
SELECT emp_name, gender FROM Employees WHERE gender != 'F';

-- ================================================================
-- Greater-than operator (>)
-- ================================================================
-- Example 1
SELECT emp_name, salary FROM Employees WHERE salary > 60000;
-- Example 2
SELECT dept_name, location FROM Departments WHERE dept_id > 30;

-- ================================================================
-- Less-than operator (<)
-- ================================================================
-- Example 1
SELECT emp_name, salary FROM Employees WHERE salary < 45000;
-- Example 2
SELECT emp_name, dept_id FROM Employees WHERE dept_id < 30;

-- ================================================================
-- Greater-than-or-equal operator (>=)
-- ================================================================
-- Example 1
SELECT emp_name, salary FROM Employees WHERE salary >= 71000;
-- Example 2
SELECT emp_name, hire_date FROM Employees WHERE hire_date >= '2022-01-01';

-- ================================================================
-- Less-than-or-equal operator (<=)
-- ================================================================
-- Example 1
SELECT emp_name, salary FROM Employees WHERE salary <= 40000;
-- Example 2
SELECT emp_name, hire_date FROM Employees WHERE hire_date <= '2019-12-31';
