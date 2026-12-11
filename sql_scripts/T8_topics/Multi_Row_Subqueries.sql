-- Topic: Subqueries - Multi Row Operators (IN, NOT IN, ANY, ALL)
-- A multi row subquery returns a LIST of values. Operators:
--   IN       - equal to ANY value in the list
--   NOT IN   - not equal to any value in the list (beware of NULLs!)
--   > ANY    - greater than at least one value  (i.e. > the MINIMUM)
--   < ANY    - less than at least one value     (i.e. < the MAXIMUM)
--   > ALL    - greater than every value         (i.e. > the MAXIMUM)
--   < ALL    - less than every value            (i.e. < the MINIMUM)
-- Unit 3 - Joins and Subqueries
-- Run 00_setup.sql, then 01_setup_unit3.sql, first.
USE company_hr;

-- ================================================================
-- IN
-- ================================================================
-- Example 1: employees who work in a Chennai department
SELECT emp_name, dept_id FROM Employees WHERE dept_id IN (SELECT dept_id FROM Departments WHERE location = 'Chennai');

-- Example 2: employees who lead at least one project
SELECT emp_name FROM Employees WHERE emp_id IN (SELECT emp_id FROM Emp_Projects WHERE role = 'Lead');

-- ================================================================
-- NOT IN - and the NULL trap
-- If the subquery list contains a NULL, "x NOT IN (..., NULL)" is never TRUE,
-- so the query returns NO rows.
-- ================================================================
-- Example 1: employees who are on no project (Emp_Projects.emp_id has no NULLs - works)
SELECT emp_name FROM Employees WHERE emp_id NOT IN (SELECT emp_id FROM Emp_Projects);

-- Example 2: departments with no employees
-- First query returns NOTHING because Employees.dept_id contains a NULL (Lakshmi Menon).
SELECT dept_name FROM Departments WHERE dept_id NOT IN (SELECT dept_id FROM Employees);
-- Fix: exclude NULLs inside the subquery -> 'Research' is returned
SELECT dept_name FROM Departments WHERE dept_id NOT IN (SELECT dept_id FROM Employees WHERE dept_id IS NOT NULL);

-- ================================================================
-- ANY (SOME is a synonym)
-- ================================================================
-- Example 1: earns more than AT LEAST ONE HR (dept 30) employee -> salary > 53000 (HR minimum)
SELECT emp_name, salary FROM Employees WHERE salary > ANY (SELECT salary FROM Employees WHERE dept_id = 30) AND dept_id <> 30;

-- Example 2: = ANY behaves exactly like IN
SELECT emp_name, dept_id FROM Employees WHERE dept_id = ANY (SELECT dept_id FROM Departments WHERE location = 'Chennai');

-- ================================================================
-- ALL
-- ================================================================
-- Example 1: earns more than EVERY employee of dept 20 -> salary > 71000 (dept 20 maximum)
SELECT emp_name, salary FROM Employees WHERE salary > ALL (SELECT salary FROM Employees WHERE dept_id = 20);

-- Example 2: hired before every member of the Data Lake project
SELECT emp_name, hire_date FROM Employees
WHERE hire_date < ALL (SELECT e.hire_date FROM Employees e JOIN Emp_Projects ep ON e.emp_id = ep.emp_id WHERE ep.project_id = 203);
