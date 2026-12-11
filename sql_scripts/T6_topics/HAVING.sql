-- Topic: GROUP BY with HAVING Clause
-- HAVING filters GROUPS (after grouping), WHERE filters ROWS (before grouping).
-- A group function such as COUNT(*) or AVG(salary) can be used in HAVING
-- but NOT in WHERE.
-- Logical order of execution:
--   FROM -> WHERE -> GROUP BY -> HAVING -> SELECT -> ORDER BY -> LIMIT
-- Unit 2 - SQL Functions
-- Run 00_setup.sql first to create the company_hr schema.
USE company_hr;

-- ================================================================
-- HAVING with COUNT
-- ================================================================
-- Example 1: departments with more than 2 employees
SELECT dept_id, COUNT(*) AS emp_count FROM Employees GROUP BY dept_id HAVING COUNT(*) > 2;

-- Example 2: departments with at least one employee earning commission
SELECT dept_id, COUNT(commission) AS commission_earners FROM Employees GROUP BY dept_id HAVING COUNT(commission) >= 1;

-- ================================================================
-- HAVING with SUM / AVG / MAX
-- ================================================================
-- Example 1: departments whose average salary is above 60000
SELECT dept_id, ROUND(AVG(salary), 2) AS avg_salary FROM Employees GROUP BY dept_id HAVING AVG(salary) > 60000;

-- Example 2: departments whose salary bill is over 1,00,000 AND whose top salary is above 70000
SELECT dept_id, SUM(salary) AS total_salary, MAX(salary) AS max_salary FROM Employees
GROUP BY dept_id HAVING SUM(salary) > 100000 AND MAX(salary) > 70000;

-- ================================================================
-- WHERE vs HAVING
-- ================================================================
-- Example 1 (expected error): a group function is not allowed in WHERE
-- Error: "Invalid use of group function" - use HAVING instead.
SELECT dept_id, COUNT(*) FROM Employees WHERE COUNT(*) > 2 GROUP BY dept_id;

-- Example 2: WHERE and HAVING together
-- WHERE first keeps only male employees, then HAVING keeps departments with 2+ of them.
SELECT dept_id, COUNT(*) AS male_count FROM Employees WHERE gender = 'M' GROUP BY dept_id HAVING COUNT(*) >= 2;

-- ================================================================
-- All clauses together: WHERE + GROUP BY + HAVING + ORDER BY + LIMIT
-- ================================================================
-- Example 1: among employees earning above 40000, departments with 2+ employees,
-- sorted by average salary (highest first)
SELECT dept_id, COUNT(*) AS emp_count, ROUND(AVG(salary), 2) AS avg_salary
FROM Employees
WHERE salary > 40000
GROUP BY dept_id
HAVING COUNT(*) >= 2
ORDER BY avg_salary DESC;

-- Example 2: the top 2 hiring years by number of hires (ignoring years with only 1 hire)
SELECT YEAR(hire_date) AS hire_year, COUNT(*) AS hires
FROM Employees
GROUP BY YEAR(hire_date)
HAVING COUNT(*) > 1
ORDER BY hires DESC, hire_year
LIMIT 2;
