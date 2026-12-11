-- Topic: Multi Table Joins; Joins with GROUP BY; JOIN with WHERE / ON / USING;
--        Rules for Multi Join Queries
-- Unit 3 - Joins and Subqueries
-- Run 00_setup.sql, then 01_setup_unit3.sql, first.
USE company_hr;

-- ================================================================
-- Rules for Multi Join Queries
--   1. To join N tables you need at least N-1 join conditions.
--      (3 tables -> 2 conditions, 4 tables -> 3 conditions)
--   2. A missing join condition produces a Cartesian product
--      (every row of one table paired with every row of the other).
--   3. Qualify column names that exist in more than one table (e.dept_id).
--   4. Put JOIN conditions in ON and row filters in WHERE - it keeps
--      the query readable and matters for OUTER joins.
--   5. Joins are processed left to right; each JOIN adds one table to
--      the result built so far.
-- ================================================================
-- Example 1 (rule 2): join condition forgotten -> 12 employees x 6 departments = 72 rows
SELECT COUNT(*) AS rows_without_condition FROM Employees e, Departments d;

-- Example 2 (rule 1): with the N-1 = 1 condition, each employee matches only their department
SELECT COUNT(*) AS rows_with_condition FROM Employees e, Departments d WHERE e.dept_id = d.dept_id;

-- ================================================================
-- Multi Table Joins (3 and 4 tables)
-- ================================================================
-- Example 1: 3 tables, 2 conditions - which employee works on which project
SELECT e.emp_name, p.project_name, ep.role, ep.hours
FROM Employees e
JOIN Emp_Projects ep ON e.emp_id = ep.emp_id
JOIN Projects p      ON ep.project_id = p.project_id
ORDER BY e.emp_name;

-- Example 2: 4 tables, 3 conditions - also show the department that OWNS the project
-- Notice Priya Nair (dept 20) consulting on 'Campus Portal' owned by Computing.
SELECT e.emp_name, p.project_name, d.dept_name AS project_owner_dept, ep.role
FROM Employees e
JOIN Emp_Projects ep ON e.emp_id = ep.emp_id
JOIN Projects p      ON ep.project_id = p.project_id
JOIN Departments d   ON p.dept_id = d.dept_id
ORDER BY d.dept_name, e.emp_name;

-- ================================================================
-- Joins with GROUP BY
-- Join first to bring the columns together, then group the joined rows.
-- ================================================================
-- Example 1: employee count and average salary per department NAME
SELECT d.dept_name, COUNT(e.emp_id) AS emp_count, ROUND(AVG(e.salary), 2) AS avg_salary
FROM Employees e JOIN Departments d ON e.dept_id = d.dept_id
GROUP BY d.dept_name
ORDER BY avg_salary DESC;

-- Example 2: number of people and total hours logged on each project
SELECT p.project_name, COUNT(ep.emp_id) AS team_size, SUM(ep.hours) AS total_hours
FROM Projects p JOIN Emp_Projects ep ON p.project_id = ep.project_id
GROUP BY p.project_name
HAVING SUM(ep.hours) > 200
ORDER BY total_hours DESC;

-- ================================================================
-- JOIN with WHERE / ON / USING
--   WHERE : old style - join condition mixed with filters
--   ON    : join condition written explicitly; works for any column names
--   USING : shortcut when the join column has the SAME name in both tables;
--           the common column appears only once and is not qualified
-- ================================================================
-- Example 1: the same query three ways - all return the employees of Chennai departments
SELECT e.emp_name, d.dept_name FROM Employees e, Departments d WHERE e.dept_id = d.dept_id AND d.location = 'Chennai';
SELECT e.emp_name, d.dept_name FROM Employees e JOIN Departments d ON e.dept_id = d.dept_id WHERE d.location = 'Chennai';
SELECT e.emp_name, d.dept_name FROM Employees e JOIN Departments d USING (dept_id) WHERE d.location = 'Chennai';

-- Example 2: USING with a 3-table join (emp_id, then project_id are common names)
SELECT emp_id, e.emp_name, project_id, p.project_name
FROM Employees e
JOIN Emp_Projects ep USING (emp_id)
JOIN Projects p      USING (project_id)
WHERE ep.role = 'Lead';
