-- Topic: Correlated Subqueries with EXISTS / NOT EXISTS
-- EXISTS (subquery)     - TRUE if the subquery returns AT LEAST ONE row
-- NOT EXISTS (subquery) - TRUE if the subquery returns NO rows
-- Only the existence of a row matters, not its values, so "SELECT 1" is
-- commonly written inside. The search stops at the first matching row.
-- Unlike NOT IN, NOT EXISTS is not affected by NULL values.
-- Unit 3 - Joins and Subqueries
-- Run 00_setup.sql, then 01_setup_unit3.sql, first.
USE company_hr;

-- ================================================================
-- EXISTS
-- ================================================================
-- Example 1: employees who are assigned to at least one project
SELECT e.emp_id, e.emp_name FROM Employees e
WHERE EXISTS (SELECT 1 FROM Emp_Projects ep WHERE ep.emp_id = e.emp_id);

-- Example 2: departments that have at least one employee earning above 80000
SELECT d.dept_name FROM Departments d
WHERE EXISTS (SELECT 1 FROM Employees e WHERE e.dept_id = d.dept_id AND e.salary > 80000);

-- ================================================================
-- NOT EXISTS
-- ================================================================
-- Example 1: employees who are not on any project
SELECT e.emp_id, e.emp_name FROM Employees e
WHERE NOT EXISTS (SELECT 1 FROM Emp_Projects ep WHERE ep.emp_id = e.emp_id);

-- Example 2: projects that nobody has been assigned to
SELECT p.project_id, p.project_name FROM Projects p
WHERE NOT EXISTS (SELECT 1 FROM Emp_Projects ep WHERE ep.project_id = p.project_id);

-- ================================================================
-- NOT EXISTS vs NOT IN when NULLs are present
-- Question: which departments have no employees? (Answer: Research)
-- ================================================================
-- Example 1: NOT IN returns NO rows - Employees.dept_id contains a NULL
SELECT d.dept_name FROM Departments d WHERE d.dept_id NOT IN (SELECT e.dept_id FROM Employees e);

-- Example 2: NOT EXISTS gives the correct answer
SELECT d.dept_name FROM Departments d WHERE NOT EXISTS (SELECT 1 FROM Employees e WHERE e.dept_id = d.dept_id);

-- ================================================================
-- Combining conditions
-- ================================================================
-- Example 1: employees who work on a project owned by a DIFFERENT department than their own
SELECT e.emp_name, e.dept_id FROM Employees e
WHERE EXISTS (SELECT 1 FROM Emp_Projects ep JOIN Projects p ON ep.project_id = p.project_id
              WHERE ep.emp_id = e.emp_id AND p.dept_id <> e.dept_id);

-- Example 2: departments where EVERY employee is on at least one project
-- (no employee exists in the department who is missing from Emp_Projects)
SELECT d.dept_name FROM Departments d
WHERE EXISTS (SELECT 1 FROM Employees e WHERE e.dept_id = d.dept_id)
  AND NOT EXISTS (SELECT 1 FROM Employees e
                  WHERE e.dept_id = d.dept_id
                    AND NOT EXISTS (SELECT 1 FROM Emp_Projects ep WHERE ep.emp_id = e.emp_id));
