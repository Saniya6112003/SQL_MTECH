-- Topic: SELECT with Wildcard Filters - LIKE (% and _)
-- Unit 1 - SQL Fundamentals
-- Run 00_setup.sql first to create the company_hr schema.
USE company_hr;

-- ================================================================
-- % wildcard - matches any sequence of characters
-- ================================================================
-- Example 1: names starting with 'A'
SELECT emp_name FROM Employees WHERE emp_name LIKE 'A%';
-- Example 2: emails ending in 'corp.com'
SELECT emp_name, email FROM Employees WHERE email LIKE '%corp.com';

-- ================================================================
-- _ wildcard - matches exactly one character
-- ================================================================
-- Example 1: matches 'Kiran Rao' (single-char wildcard for the first letter)
SELECT emp_name FROM Employees WHERE emp_name LIKE '_iran Rao';
-- Example 2: matches 'Neha Joshi' (single-char wildcard mid-word)
SELECT emp_name FROM Employees WHERE emp_name LIKE 'Neh_ Joshi';
