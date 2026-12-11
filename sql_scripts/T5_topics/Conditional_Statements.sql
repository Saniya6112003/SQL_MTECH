-- Topic: Conditional Statements - CASE, IF, IFNULL, NULLIF
-- These let a query return different values depending on a condition,
-- similar to if / else in a programming language.
-- Unit 2 - SQL Functions
-- Run 00_setup.sql first to create the company_hr schema.
USE company_hr;

-- ================================================================
-- Searched CASE - each WHEN has its own condition
--   CASE WHEN condition1 THEN result1
--        WHEN condition2 THEN result2
--        ELSE default_result END
-- Conditions are checked top to bottom; the FIRST true one wins.
-- ================================================================
-- Example 1: salary band
SELECT emp_name, salary,
       CASE WHEN salary >= 80000 THEN 'High'
            WHEN salary >= 50000 THEN 'Medium'
            ELSE 'Low' END AS salary_band
FROM Employees;

-- Example 2: experience level based on years since hiring
SELECT emp_name, hire_date,
       CASE WHEN TIMESTAMPDIFF(YEAR, hire_date, CURDATE()) >= 7 THEN 'Senior'
            WHEN TIMESTAMPDIFF(YEAR, hire_date, CURDATE()) >= 4 THEN 'Mid-level'
            ELSE 'Junior' END AS experience_level
FROM Employees;

-- ================================================================
-- Simple CASE - compares ONE expression against a list of values
--   CASE expression WHEN value1 THEN result1 ... ELSE default END
-- ================================================================
-- Example 1: decode gender codes into words
SELECT emp_name, gender, CASE gender WHEN 'M' THEN 'Male' WHEN 'F' THEN 'Female' ELSE 'Unknown' END AS gender_text FROM Employees;

-- Example 2: department-wise bonus percentage
-- No ELSE here, so departments not listed (and NULL) get NULL.
SELECT emp_name, dept_id, salary,
       CASE dept_id WHEN 10 THEN 10 WHEN 20 THEN 8 WHEN 30 THEN 5 END AS bonus_percent
FROM Employees;

-- ================================================================
-- IF(condition, value_if_true, value_if_false) - MySQL shorthand for a 2-way CASE
-- ================================================================
-- Example 1: does the employee earn commission?
SELECT emp_name, commission, IF(commission IS NULL, 'No', 'Yes') AS earns_commission FROM Employees;

-- Example 2: 5% increment only for salaries below 50000
SELECT emp_name, salary, IF(salary < 50000, salary * 1.05, salary) AS revised_salary FROM Employees;

-- ================================================================
-- IFNULL(value, replacement) and NULLIF(a, b)
-- IFNULL - returns replacement when value is NULL (see also COALESCE in BIN_CAST_COALESCE.sql)
-- NULLIF - returns NULL when a = b, otherwise returns a
--          (commonly used to avoid divide-by-zero)
-- ================================================================
-- Example 1: IFNULL - show 'Not Assigned' for an employee without a department
SELECT emp_name, IFNULL(CAST(dept_id AS CHAR), 'Not Assigned') AS department FROM Employees;

-- Example 2: NULLIF - dividing by zero is avoided because NULLIF(0, 0) gives NULL
SELECT 100 / NULLIF(0, 0) AS safe_division, NULLIF(5, 5) AS same_values, NULLIF(5, 3) AS different_values;

-- Bonus: CASE inside ORDER BY - custom sort order (Finance first, then HR, then the rest)
SELECT dept_name FROM Departments
ORDER BY CASE dept_name WHEN 'Finance' THEN 1 WHEN 'HR' THEN 2 ELSE 3 END, dept_name;
