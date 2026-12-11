-- Topic: Join with Row Selection; Natural Join; Equi Join; Non-Equi Join
-- Unit 3 - Joins and Subqueries
-- Run 00_setup.sql, then 01_setup_unit3.sql, first.
USE company_hr;

-- ================================================================
-- Equi Join - join condition uses the equality operator (=)
-- This is the most common join (also called an INNER JOIN).
-- ================================================================
-- Example 1: employees with their department location
SELECT e.emp_name, d.dept_name, d.location FROM Employees e INNER JOIN Departments d ON e.dept_id = d.dept_id;

-- Example 2: projects with the name of the department that owns them
SELECT p.project_name, p.budget, d.dept_name FROM Projects p INNER JOIN Departments d ON p.dept_id = d.dept_id;

-- ================================================================
-- Join with Row Selection - an extra WHERE condition filters the joined rows
-- ================================================================
-- Example 1: only employees working in Chennai with a salary above 50000
SELECT e.emp_name, e.salary, d.dept_name, d.location
FROM Employees e JOIN Departments d ON e.dept_id = d.dept_id
WHERE d.location = 'Chennai' AND e.salary > 50000;

-- Example 2: projects started in 2025 with a budget of at least 5 lakh
SELECT p.project_name, p.start_date, p.budget, d.dept_name
FROM Projects p JOIN Departments d ON p.dept_id = d.dept_id
WHERE YEAR(p.start_date) = 2025 AND p.budget >= 500000;

-- ================================================================
-- Non-Equi Join - join condition uses an operator OTHER than =
-- (BETWEEN, <, >, <=, >=, <>). Used when the tables share no common
-- column but are related through a range of values.
-- ================================================================
-- Example 1: salary grade of each employee (salary falls inside the grade's range)
SELECT e.emp_name, e.salary, g.grade, g.min_salary, g.max_salary
FROM Employees e JOIN Salary_Grades g ON e.salary BETWEEN g.min_salary AND g.max_salary
ORDER BY g.grade, e.salary;

-- Example 2: non-equi join + GROUP BY - how many employees fall in each grade
SELECT g.grade, COUNT(*) AS emp_count
FROM Employees e JOIN Salary_Grades g ON e.salary >= g.min_salary AND e.salary <= g.max_salary
GROUP BY g.grade;

-- ================================================================
-- Natural Join - joins automatically on ALL columns with the SAME NAME
-- in both tables; no ON / USING clause is written.
-- Convenient, but risky: adding a same-named column later silently
-- changes the join condition.
-- ================================================================
-- Example 1: Employees and Departments share only dept_id, so this equals an equi join on dept_id
SELECT emp_name, dept_id, dept_name FROM Employees NATURAL JOIN Departments;

-- Example 2 (the risk): Employees, Emp_Projects and Projects share emp_id, project_id
-- AND dept_id. NATURAL JOIN therefore ALSO requires Employees.dept_id = Projects.dept_id,
-- so cross-department work (Arun on 'Data Lake', Priya on 'Campus Portal') disappears.
SELECT emp_name, project_name FROM Employees NATURAL JOIN Emp_Projects NATURAL JOIN Projects ORDER BY emp_name;
-- Compare with the explicit join, which returns all 12 assignments:
SELECT e.emp_name, p.project_name
FROM Employees e JOIN Emp_Projects ep ON e.emp_id = ep.emp_id JOIN Projects p ON ep.project_id = p.project_id
ORDER BY e.emp_name;
