-- Topic: Date Functions
-- Unit 1 - SQL Fundamentals
-- Run 00_setup.sql first to create the company_hr schema.
USE company_hr;

-- ================================================================
-- Current date / current timestamp
-- ================================================================
-- Example 1
SELECT CURDATE() AS today;
-- Example 2
SELECT NOW() AS now_timestamp;

-- ================================================================
-- Extracting date parts (YEAR, MONTH, DAY)
-- ================================================================
-- Example 1
SELECT emp_name, hire_date, YEAR(hire_date) AS hire_year, MONTH(hire_date) AS hire_month FROM Employees;
-- Example 2
SELECT emp_name, dob, DAY(dob) AS birth_day, YEAR(dob) AS birth_year FROM Employees;

-- ================================================================
-- DATEDIFF - difference between two dates
-- ================================================================
-- Example 1
SELECT emp_name, hire_date, DATEDIFF(CURDATE(), hire_date) AS days_employed FROM Employees;
-- Example 2
SELECT emp_name, dob, DATEDIFF(CURDATE(), dob) AS days_since_birth FROM Employees;

-- ================================================================
-- DATE_FORMAT - formatting a date for display
-- ================================================================
-- Example 1
SELECT emp_name, DATE_FORMAT(hire_date, '%d-%M-%Y') AS formatted_hire_date FROM Employees;
-- Example 2
SELECT emp_name, DATE_FORMAT(dob, '%W, %d %b %Y') AS formatted_dob FROM Employees;
