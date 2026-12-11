-- Topic: Sorting using ORDER BY (Ascending / Descending)
-- ORDER BY is the LAST clause of a SELECT and sorts the final result.
--   ASC  - smallest to largest, A to Z, oldest to newest (default)
--   DESC - largest to smallest, Z to A, newest to oldest
-- In MySQL, NULL values come first in ASC order and last in DESC order.
-- Unit 2 - SQL Functions
-- Run 00_setup.sql first to create the company_hr schema.
USE company_hr;

-- ================================================================
-- Ascending order (ASC)
-- ================================================================
-- Example 1: salaries from lowest to highest (ASC is the default, so it is optional)
SELECT emp_name, salary FROM Employees ORDER BY salary;

-- Example 2: names alphabetically (string comparison is case-insensitive by default)
SELECT emp_name FROM Employees ORDER BY emp_name ASC;

-- ================================================================
-- Descending order (DESC)
-- ================================================================
-- Example 1: highest salary first
SELECT emp_name, salary FROM Employees ORDER BY salary DESC;

-- Example 2: most recently hired first
SELECT emp_name, hire_date FROM Employees ORDER BY hire_date DESC;

-- ================================================================
-- Sorting on multiple columns
-- Rows are sorted by the first column; the second column only breaks ties.
-- ================================================================
-- Example 1: by department (ascending), then salary within each department (descending)
SELECT emp_name, dept_id, salary FROM Employees ORDER BY dept_id ASC, salary DESC;

-- Example 2: by gender, then name
SELECT emp_name, gender FROM Employees ORDER BY gender, emp_name;

-- ================================================================
-- Sorting on an alias, an expression, or a column position
-- ================================================================
-- Example 1: sort by a computed column alias
SELECT emp_name, salary, salary * 12 AS annual_salary FROM Employees ORDER BY annual_salary DESC;

-- Example 2: sort by column position (3 = third column in the SELECT list, i.e. salary)
SELECT emp_name, dept_id, salary FROM Employees ORDER BY 3 DESC;

-- Bonus: where do NULLs go? commission is NULL for several employees.
SELECT emp_name, commission FROM Employees ORDER BY commission ASC;
SELECT emp_name, commission FROM Employees ORDER BY commission DESC;
