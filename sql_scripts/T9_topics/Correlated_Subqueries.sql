-- Topic: Correlated Subqueries
-- A correlated subquery REFERS TO A COLUMN OF THE OUTER QUERY, so it cannot
-- run on its own. It is re-evaluated ONCE FOR EVERY ROW of the outer query:
--   1. outer query picks a row         (e.g. Meena, dept 30)
--   2. inner query runs using that row (AVG salary WHERE dept_id = 30)
--   3. outer WHERE compares the two    (85000 > 69000 -> keep the row)
--   4. repeat for the next outer row
-- Non-correlated (T8): inner query runs ONCE, independent of the outer query.
-- Unit 3 - Joins and Subqueries
-- Run 00_setup.sql, then 01_setup_unit3.sql, first.
USE company_hr;

-- ================================================================
-- Non-correlated vs correlated
-- ================================================================
-- Example 1: NON-correlated - compared with the COMPANY average (one value for all rows)
SELECT emp_name, dept_id, salary FROM Employees WHERE salary > (SELECT AVG(salary) FROM Employees);

-- Example 2: CORRELATED - compared with the employee's OWN DEPARTMENT average
-- e.dept_id inside the subquery links it to the current outer row.
SELECT e.emp_name, e.dept_id, e.salary FROM Employees e
WHERE e.salary > (SELECT AVG(x.salary) FROM Employees x WHERE x.dept_id = e.dept_id);

-- ================================================================
-- Correlated subquery in WHERE
-- ================================================================
-- Example 1: highest-paid employee in each department
SELECT e.emp_name, e.dept_id, e.salary FROM Employees e
WHERE e.salary = (SELECT MAX(x.salary) FROM Employees x WHERE x.dept_id = e.dept_id);

-- Example 2: the most recently hired employee of each department
SELECT e.emp_name, e.dept_id, e.hire_date FROM Employees e
WHERE e.hire_date = (SELECT MAX(x.hire_date) FROM Employees x WHERE x.dept_id = e.dept_id);

-- ================================================================
-- Correlated subquery in the SELECT list - computed once per output row
-- ================================================================
-- Example 1: number of projects and total hours for every employee
SELECT e.emp_name,
       (SELECT COUNT(*)   FROM Emp_Projects ep WHERE ep.emp_id = e.emp_id) AS project_count,
       (SELECT SUM(hours) FROM Emp_Projects ep WHERE ep.emp_id = e.emp_id) AS total_hours
FROM Employees e;

-- Example 2: for each department, its headcount and the name of its top earner
SELECT d.dept_name,
       (SELECT COUNT(*) FROM Employees e WHERE e.dept_id = d.dept_id) AS headcount,
       (SELECT e.emp_name FROM Employees e WHERE e.dept_id = d.dept_id ORDER BY e.salary DESC LIMIT 1) AS top_earner
FROM Departments d;

-- ================================================================
-- Nth highest salary using a correlated subquery
-- A salary is the Nth highest if exactly N-1 distinct salaries are greater than it.
-- ================================================================
-- Example 1: 3rd highest salary in the company (N = 3 -> 2 salaries above it)
SELECT e.emp_name, e.salary FROM Employees e
WHERE 2 = (SELECT COUNT(DISTINCT x.salary) FROM Employees x WHERE x.salary > e.salary);

-- Example 2: top 2 earners of EACH department (fewer than 2 colleagues earn more)
SELECT e.emp_name, e.dept_id, e.salary FROM Employees e
WHERE (SELECT COUNT(*) FROM Employees x WHERE x.dept_id = e.dept_id AND x.salary > e.salary) < 2
ORDER BY e.dept_id, e.salary DESC;
