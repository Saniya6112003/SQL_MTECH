-- Topic: Date Functions and Formatting (TO_DATE, TO_NUMBER, TO_CHAR)
-- TO_DATE / TO_NUMBER / TO_CHAR are Oracle names; the MySQL equivalents
-- used here are STR_TO_DATE, CAST/CONVERT, and DATE_FORMAT.
-- Unit 1 - SQL Fundamentals
-- Run 00_setup.sql first to create the company_hr schema.
USE company_hr;

-- ================================================================
-- STR_TO_DATE - MySQL equivalent of TO_DATE (string -> DATE)
--Used when you have a date stored as text and want MySQL to interpret it as a DATE.
-- ================================================================
-- Example 1
SELECT STR_TO_DATE('14-08-2026', '%d-%m-%Y') AS parsed_date;
-- Example 2
SELECT STR_TO_DATE('August 14, 2026', '%M %d, %Y') AS parsed_date2;

-- ================================================================
-- CAST / CONVERT - MySQL equivalent of TO_NUMBER (string -> number)
-- ================================================================
-- Example 1
SELECT CAST('45000.50' AS DECIMAL(10,2)) AS salary_as_number;
-- Example 2
SELECT CONVERT('120', UNSIGNED) AS qty_as_number;

-- ================================================================
-- DATE_FORMAT - MySQL equivalent of TO_CHAR (date -> formatted string)
-- ================================================================
-- Example 1
SELECT emp_name, DATE_FORMAT(hire_date, '%Y/%m/%d') AS hire_date_str FROM Employees;
-- Example 2
SELECT emp_name, DATE_FORMAT(dob, '%d-%b-%Y') AS dob_str FROM Employees;
