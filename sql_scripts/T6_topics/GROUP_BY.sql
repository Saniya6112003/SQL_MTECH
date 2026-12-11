-- Topic: GROUP BY with Aggregate Functions (without HAVING)
-- GROUP BY splits the rows into groups that share the same value(s),
-- then each group function is calculated separately for every group.
-- Rule: every column in the SELECT list must either be in the GROUP BY
--       or be inside a group function.
-- Unit 2 - SQL Functions
-- Run 00_setup.sql first to create the company_hr schema.
USE company_hr;

-- ================================================================
-- GROUP BY a single column
-- ================================================================
-- Example 1: number of employees in each department
SELECT dept_id, COUNT(*) AS emp_count FROM Employees GROUP BY dept_id;

-- Example 2: total, average, highest and lowest salary per department
SELECT dept_id, SUM(salary) AS total_salary, ROUND(AVG(salary), 2) AS avg_salary, MAX(salary) AS max_salary, MIN(salary) AS min_salary
FROM Employees GROUP BY dept_id;

-- ================================================================
-- GROUP BY multiple columns
-- One group is formed for every unique COMBINATION of the columns.
-- ================================================================
-- Example 1: employee count for each (department, gender) pair
SELECT dept_id, gender, COUNT(*) AS emp_count FROM Employees GROUP BY dept_id, gender;

-- Example 2: average salary per gender within each department
SELECT dept_id, gender, ROUND(AVG(salary), 2) AS avg_salary FROM Employees GROUP BY dept_id, gender ORDER BY dept_id, gender;

-- ================================================================
-- GROUP BY an expression, and NULL values in GROUP BY
-- ================================================================
-- Example 1: group by the YEAR of hiring - how many joined each year
SELECT YEAR(hire_date) AS hire_year, COUNT(*) AS hires FROM Employees GROUP BY YEAR(hire_date) ORDER BY hire_year;

-- Example 2: all NULL dept_id values form ONE group of their own
-- (Lakshmi Menon has no department, so she appears in the NULL group)
SELECT dept_id, COUNT(*) AS emp_count, GROUP_CONCAT(emp_name) AS employees FROM Employees GROUP BY dept_id;

-- Bonus: GROUP BY with WHERE - WHERE filters ROWS first, then groups are formed
-- Only employees hired from 2020 onwards are counted.
SELECT dept_id, COUNT(*) AS hired_since_2020 FROM Employees WHERE hire_date >= '2020-01-01' GROUP BY dept_id;
