-- Topic: Using BIN, CAST, COALESCE
-- BIN      - converts a number to its binary (base-2) string
-- CAST     - converts a value from one data type to another
-- COALESCE - returns the first non-NULL value from a list
-- Unit 2 - SQL Functions
-- Run 00_setup.sql first to create the company_hr schema.
USE company_hr;

-- ================================================================
-- BIN(n) - binary representation of a number
-- The result is a string, e.g. BIN(10) = '1010'.
-- ================================================================
-- Example 1: binary form of small literal numbers
SELECT BIN(5) AS bin_5, BIN(10) AS bin_10, BIN(255) AS bin_255;

-- Example 2: binary form of each department id
SELECT dept_id, dept_name, BIN(dept_id) AS dept_id_binary FROM Departments;

-- ================================================================
-- CAST(value AS type) - explicit type conversion
-- Common target types in MySQL: SIGNED, UNSIGNED, DECIMAL(p,s), CHAR, DATE
-- ================================================================
-- Example 1: DECIMAL salary -> integer (SIGNED) and -> string (CHAR)
SELECT emp_name, salary, CAST(salary AS SIGNED) AS salary_int, CAST(salary AS CHAR) AS salary_text FROM Employees;

-- Example 2: string -> DATE, and number -> DECIMAL with fixed decimals
-- CAST to DATE lets text be compared/calculated as a real date.
SELECT CAST('2026-10-26' AS DATE) AS as_date,
       DATEDIFF(CAST('2026-12-31' AS DATE), CAST('2026-10-26' AS DATE)) AS days_between,
       CAST(10 / 3 AS DECIMAL(6,2)) AS as_decimal;

-- ================================================================
-- COALESCE(v1, v2, ...) - first value in the list that is NOT NULL
-- ================================================================
-- Example 1: show 0 instead of NULL commission, then compute total pay safely
-- (salary + NULL would be NULL; salary + COALESCE(commission, 0) is not)
SELECT emp_name, salary, commission, COALESCE(commission, 0) AS commission_or_zero,
       salary + COALESCE(commission, 0) AS total_pay
FROM Employees;

-- Example 2: COALESCE with several fallbacks - checks each value in order
-- dept_id is NULL for Lakshmi Menon, so the text fallback is used for her.
SELECT emp_name, dept_id, COALESCE(CAST(dept_id AS CHAR), 'Not Assigned') AS dept_display,
       COALESCE(commission, NULL, 0) AS first_non_null
FROM Employees;
