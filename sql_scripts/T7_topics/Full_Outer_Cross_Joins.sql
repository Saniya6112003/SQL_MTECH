-- Topic: Full Outer Join; Cross Join; Self Join - Examples and Usage
-- Unit 3 - Joins and Subqueries
-- Run 00_setup.sql, then 01_setup_unit3.sql, first.
USE company_hr;

-- ================================================================
-- FULL OUTER JOIN - all rows from BOTH tables; NULLs where there is no match
-- MySQL/MariaDB do NOT support the FULL OUTER JOIN keyword. It is written as:
--   LEFT JOIN  UNION  RIGHT JOIN
-- UNION also removes the duplicate matched rows that both halves return.
-- ================================================================
-- Example 1 (expected error): FULL OUTER JOIN keyword is not supported in MySQL
SELECT e.emp_name, d.dept_name FROM Employees e FULL OUTER JOIN Departments d ON e.dept_id = d.dept_id;

-- Example 2: the MySQL way - employees without a department (Lakshmi Menon)
-- AND departments without employees (Research) both appear.
SELECT e.emp_name, d.dept_name FROM Employees e LEFT JOIN Departments d ON e.dept_id = d.dept_id
UNION
SELECT e.emp_name, d.dept_name FROM Employees e RIGHT JOIN Departments d ON e.dept_id = d.dept_id;

-- Bonus: show only the unmatched rows from both sides
SELECT e.emp_name, d.dept_name FROM Employees e LEFT JOIN Departments d ON e.dept_id = d.dept_id WHERE d.dept_id IS NULL
UNION
SELECT e.emp_name, d.dept_name FROM Employees e RIGHT JOIN Departments d ON e.dept_id = d.dept_id WHERE e.emp_id IS NULL;

-- ================================================================
-- CROSS JOIN - Cartesian product: every row of A paired with every row of B
-- Rows returned = rows(A) x rows(B). No join condition is used.
-- Useful for generating all combinations (schedules, test data, grids).
-- ================================================================
-- Example 1: every department paired with every salary grade (6 x 4 = 24 rows)
SELECT d.dept_name, g.grade FROM Departments d CROSS JOIN Salary_Grades g ORDER BY d.dept_name, g.grade;

-- Example 2: every possible (employee, project) pairing for the Computing department
-- (2 employees x 2 Computing projects = 4 rows) - e.g. to plan staffing
SELECT e.emp_name, p.project_name
FROM Employees e CROSS JOIN Projects p
WHERE e.dept_id = 10 AND p.dept_id = 10;

-- ================================================================
-- SELF JOIN - a table joined to ITSELF using two different aliases
-- ================================================================
-- Example 1: pairs of colleagues who work in the same department
-- e1.emp_id < e2.emp_id prevents pairing a person with themselves and
-- listing the same pair twice (A-B and B-A).
SELECT e1.emp_name AS employee_1, e2.emp_name AS employee_2, e1.dept_id
FROM Employees e1 JOIN Employees e2 ON e1.dept_id = e2.dept_id AND e1.emp_id < e2.emp_id
ORDER BY e1.dept_id;

-- Example 2: employees who earn more than a colleague in the same department (non-equi self join)
SELECT e1.emp_name AS higher_paid, e1.salary, e2.emp_name AS lower_paid, e2.salary
FROM Employees e1 JOIN Employees e2 ON e1.dept_id = e2.dept_id AND e1.salary > e2.salary
ORDER BY e1.dept_id;
