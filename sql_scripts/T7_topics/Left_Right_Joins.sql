-- Topic: Left Join and Right Join - Syntax and Examples
-- INNER JOIN returns only matching rows. OUTER joins also keep the rows
-- that have NO match, filling the other table's columns with NULL.
--   LEFT JOIN  : all rows of the LEFT table  + matching rows of the right
--   RIGHT JOIN : all rows of the RIGHT table + matching rows of the left
-- Syntax:
--   SELECT ... FROM table_a a LEFT  JOIN table_b b ON a.col = b.col;
--   SELECT ... FROM table_a a RIGHT JOIN table_b b ON a.col = b.col;
-- Unit 3 - Joins and Subqueries
-- Run 00_setup.sql, then 01_setup_unit3.sql, first.
USE company_hr;

-- ================================================================
-- LEFT JOIN (LEFT OUTER JOIN)
-- ================================================================
-- Example 1: every employee, with department name if one exists
-- Lakshmi Menon has no department -> dept_name is NULL (an INNER JOIN would drop her)
SELECT e.emp_name, e.dept_id, d.dept_name FROM Employees e LEFT JOIN Departments d ON e.dept_id = d.dept_id;

-- Example 2: every employee with their project count - employees on no project show 0
-- COUNT(ep.project_id) counts only non-NULL matches, so unmatched employees get 0.
SELECT e.emp_name, COUNT(ep.project_id) AS project_count
FROM Employees e LEFT JOIN Emp_Projects ep ON e.emp_id = ep.emp_id
GROUP BY e.emp_id, e.emp_name
ORDER BY project_count, e.emp_name;

-- ================================================================
-- RIGHT JOIN (RIGHT OUTER JOIN)
-- ================================================================
-- Example 1: every department, with its employees - 'Research' (dept 70) has none
SELECT e.emp_name, d.dept_id, d.dept_name FROM Employees e RIGHT JOIN Departments d ON e.dept_id = d.dept_id;

-- Example 2: every project, with the people assigned - 'AI Chatbot' has nobody yet
SELECT ep.emp_id, ep.role, p.project_name FROM Emp_Projects ep RIGHT JOIN Projects p ON ep.project_id = p.project_id ORDER BY p.project_name;

-- ================================================================
-- Finding UNMATCHED rows (anti join): LEFT/RIGHT JOIN + WHERE ... IS NULL
-- ================================================================
-- Example 1: employees who are not assigned to any project
SELECT e.emp_id, e.emp_name FROM Employees e LEFT JOIN Emp_Projects ep ON e.emp_id = ep.emp_id WHERE ep.emp_id IS NULL;

-- Example 2: departments with no employees
SELECT d.dept_id, d.dept_name FROM Employees e RIGHT JOIN Departments d ON e.dept_id = d.dept_id WHERE e.emp_id IS NULL;

-- Bonus: a RIGHT JOIN is a LEFT JOIN with the tables swapped - these two return the same rows
SELECT d.dept_name, e.emp_name FROM Employees e RIGHT JOIN Departments d ON e.dept_id = d.dept_id ORDER BY d.dept_name, e.emp_name;
SELECT d.dept_name, e.emp_name FROM Departments d LEFT JOIN Employees e ON e.dept_id = d.dept_id ORDER BY d.dept_name, e.emp_name;
