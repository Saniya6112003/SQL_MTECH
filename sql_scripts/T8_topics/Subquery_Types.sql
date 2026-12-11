-- Topic: Types of Subqueries
--   1. Scalar subquery        - returns one value; can be used in SELECT, WHERE, HAVING
--   2. Multi row subquery     - returns one column, many rows (IN / ANY / ALL)
--   3. Multi column subquery  - returns several columns compared as a pair
--   4. Inline view / derived table - a subquery in FROM, treated as a temporary table
--   5. Nested subquery        - a subquery inside another subquery
--   6. Correlated subquery    - inner query refers to the outer row (see T9)
-- Unit 3 - Joins and Subqueries
-- Run 00_setup.sql, then 01_setup_unit3.sql, first.
USE company_hr;

-- ================================================================
-- Scalar subquery in the SELECT list
-- ================================================================
-- Example 1: each salary next to the company average and the difference from it
SELECT emp_name, salary,
       (SELECT ROUND(AVG(salary), 2) FROM Employees)          AS company_avg,
       salary - (SELECT ROUND(AVG(salary), 2) FROM Employees) AS diff_from_avg
FROM Employees;

-- Example 2: each salary as a percentage of the total salary bill
SELECT emp_name, salary, ROUND(salary * 100 / (SELECT SUM(salary) FROM Employees), 2) AS pct_of_total FROM Employees;

-- ================================================================
-- Multi column subquery - compare a PAIR of values at once
-- ================================================================
-- Example 1: highest-paid employee of each department
-- (dept_id, salary) must match one of the (dept_id, MAX(salary)) pairs.
SELECT emp_name, dept_id, salary FROM Employees
WHERE (dept_id, salary) IN (SELECT dept_id, MAX(salary) FROM Employees GROUP BY dept_id);

-- Example 2: lowest-paid employee of each department
SELECT emp_name, dept_id, salary FROM Employees
WHERE (dept_id, salary) IN (SELECT dept_id, MIN(salary) FROM Employees GROUP BY dept_id);

-- ================================================================
-- Inline view / Derived table - subquery in FROM (must have an alias)
-- ================================================================
-- Example 1: department averages computed in a derived table, then joined back
-- to list employees earning above THEIR department's average
SELECT e.emp_name, e.dept_id, e.salary, da.dept_avg
FROM Employees e
JOIN (SELECT dept_id, ROUND(AVG(salary), 2) AS dept_avg FROM Employees GROUP BY dept_id) AS da
  ON e.dept_id = da.dept_id
WHERE e.salary > da.dept_avg;

-- Example 2: aggregate of an aggregate - the highest department average
SELECT MAX(dept_avg) AS highest_dept_avg FROM (SELECT dept_id, AVG(salary) AS dept_avg FROM Employees GROUP BY dept_id) AS t;

-- ================================================================
-- Nested subqueries - subquery inside a subquery (innermost runs first)
-- ================================================================
-- Example 1: employees working on projects owned by the Finance department
--   innermost: Finance's dept_id -> middle: its project ids -> outer: employees on them
SELECT emp_name FROM Employees
WHERE emp_id IN (SELECT emp_id FROM Emp_Projects
                 WHERE project_id IN (SELECT project_id FROM Projects
                                      WHERE dept_id = (SELECT dept_id FROM Departments WHERE dept_name = 'Finance')));

-- Example 2: second highest salary (highest salary that is below the maximum)
SELECT MAX(salary) AS second_highest FROM Employees WHERE salary < (SELECT MAX(salary) FROM Employees);
