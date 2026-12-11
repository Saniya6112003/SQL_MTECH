-- Topic: Subqueries - Need for Subqueries; Single Row Operators
-- A subquery (inner query) is a SELECT written inside another SQL statement
-- (outer query). The inner query runs FIRST and its result is used by the outer query.
-- Rules:
--   * A subquery is enclosed in parentheses ( ).
--   * A SINGLE ROW subquery returns exactly one value -> use =, <>, >, <, >=, <=
--   * A MULTI ROW subquery returns many values -> use IN, ANY, ALL (see Multi_Row_Subqueries.sql)
--   * Using a single row operator with a multi row subquery is an error.
-- Unit 3 - Joins and Subqueries
-- Run 00_setup.sql, then 01_setup_unit3.sql, first.
USE company_hr;

-- ================================================================
-- Need for Subqueries
-- Question: "Who earns more than the company average?"
-- Without a subquery it takes TWO queries, and the value must be copied by hand.
-- ================================================================
-- Example 1: the two-step way - step 1 finds the average, step 2 uses the typed-in value
SELECT AVG(salary) AS avg_salary FROM Employees;
SELECT emp_name, salary FROM Employees WHERE salary > 59333.33;

-- Example 2: the subquery way - one query, always uses the current average
SELECT emp_name, salary FROM Employees WHERE salary > (SELECT AVG(salary) FROM Employees);

-- ================================================================
-- Single row operator =
-- ================================================================
-- Example 1: employee(s) with the highest salary
SELECT emp_name, salary FROM Employees WHERE salary = (SELECT MAX(salary) FROM Employees);

-- Example 2: employees in the same department as 'Priya Nair'
SELECT emp_name, dept_id FROM Employees WHERE dept_id = (SELECT dept_id FROM Employees WHERE emp_name = 'Priya Nair');

-- ================================================================
-- Single row operators >, <, >=, <=, <>
-- ================================================================
-- Example 1: employees hired after 'Kiran Rao'
SELECT emp_name, hire_date FROM Employees WHERE hire_date > (SELECT hire_date FROM Employees WHERE emp_name = 'Kiran Rao');

-- Example 2: employees outside the Finance department who earn less than Finance's lowest salary
-- Lakshmi Menon (39000) is NOT listed: her dept_id is NULL, and NULL <> 40 is never TRUE.
SELECT emp_name, dept_id, salary FROM Employees
WHERE salary < (SELECT MIN(salary) FROM Employees WHERE dept_id = (SELECT dept_id FROM Departments WHERE dept_name = 'Finance'))
  AND dept_id <> (SELECT dept_id FROM Departments WHERE dept_name = 'Finance');

-- ================================================================
-- Subquery in HAVING, and a common error
-- ================================================================
-- Example 1: departments whose average salary is above the company average
SELECT dept_id, ROUND(AVG(salary), 2) AS dept_avg FROM Employees
GROUP BY dept_id HAVING AVG(salary) > (SELECT AVG(salary) FROM Employees);

-- Example 2 (expected error): '=' used with a subquery that returns MANY rows
-- Error: "Subquery returns more than 1 row" - use IN instead.
SELECT emp_name FROM Employees WHERE dept_id = (SELECT dept_id FROM Departments WHERE location = 'Chennai');
