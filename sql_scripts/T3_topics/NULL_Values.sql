-- Topic: Working with NULL Values
-- Unit 1 - SQL Fundamentals
-- Run 00_setup.sql first to create the company_hr schema.
USE company_hr;

-- ================================================================
-- IS NULL / IS NOT NULL
-- ================================================================
-- Example 1: rows where commission is NULL
SELECT emp_name, commission FROM Employees WHERE commission IS NULL;
-- Example 2: rows where commission is NOT NULL
SELECT emp_name, commission FROM Employees WHERE commission IS NOT NULL;

-- ================================================================
-- IFNULL / COALESCE - substituting a value in place of NULL
-- Both IFNULL() and COALESCE() are used to replace NULL with another value.
-- ================================================================
-- Example 1: IFNULL (MySQL-specific)
--IFNULL(value, replacement) checks whether the value is NULL.
SELECT emp_name, IFNULL(commission, 0) AS commission_or_zero FROM Employees;

-- Example 2: COALESCE (ANSI SQL standard)
--For this simple case, it gives the same result as IFNULL().But COALESCE() can check multiple values
SELECT emp_name, COALESCE(commission, 0) AS commission_coalesced FROM Employees;
