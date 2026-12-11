-- Topic: Window Functions
-- A window function calculates a value across a set of rows related to the
-- current row (the "window") WITHOUT collapsing them like GROUP BY does -
-- every row stays in the output.
--   function() OVER ( [PARTITION BY col] [ORDER BY col] )
--   PARTITION BY - splits rows into groups (like GROUP BY, but rows are kept)
--   ORDER BY     - order of rows inside each partition
-- Requires MySQL 8.0+ or MariaDB 10.2+.
-- NOTE: the XAMPP server in this project is MariaDB 10.1, which does NOT support
--       window functions. Each section ends with a "10.1 fallback" that gives the
--       same result using a correlated subquery (see T9).
-- Unit 3 - Joins and Subqueries
-- Run 00_setup.sql, then 01_setup_unit3.sql, first.
USE company_hr;

-- ================================================================
-- Aggregate window functions - SUM / AVG / COUNT ... OVER
-- ================================================================
-- Example 1: each employee's salary next to their department's average and headcount
-- Compare with GROUP BY, which would return one row per department instead.
SELECT emp_name, dept_id, salary,
       ROUND(AVG(salary) OVER (PARTITION BY dept_id), 2) AS dept_avg,
       COUNT(*) OVER (PARTITION BY dept_id)              AS dept_headcount
FROM Employees;

-- Example 2: running total of salary in hiring order (ORDER BY inside OVER makes it cumulative)
SELECT emp_name, hire_date, salary, SUM(salary) OVER (ORDER BY hire_date) AS running_salary_bill FROM Employees;

-- 10.1 fallback for Example 1
SELECT e.emp_name, e.dept_id, e.salary,
       (SELECT ROUND(AVG(x.salary), 2) FROM Employees x WHERE x.dept_id = e.dept_id) AS dept_avg
FROM Employees e;

-- ================================================================
-- Ranking functions - ROW_NUMBER, RANK, DENSE_RANK
--   ROW_NUMBER - 1, 2, 3, 4  (always unique, ties broken arbitrarily)
--   RANK       - 1, 2, 2, 4  (ties share a rank, next rank is SKIPPED)
--   DENSE_RANK - 1, 2, 2, 3  (ties share a rank, NO gap)
-- ================================================================
-- Example 1: rank all employees by salary (highest first)
SELECT emp_name, salary,
       ROW_NUMBER() OVER (ORDER BY salary DESC) AS row_num,
       RANK()       OVER (ORDER BY salary DESC) AS rnk,
       DENSE_RANK() OVER (ORDER BY salary DESC) AS dense_rnk
FROM Employees;

-- Example 2: rank within each department, then keep the top earner of each
SELECT emp_name, dept_id, salary, dept_rank FROM (
    SELECT emp_name, dept_id, salary, RANK() OVER (PARTITION BY dept_id ORDER BY salary DESC) AS dept_rank
    FROM Employees
) AS ranked
WHERE dept_rank = 1;

-- Bonus: seeing the difference on TIES. All salaries are different, so in Example 1
-- RANK and DENSE_RANK agree. Department headcounts do tie (four departments have 2):
-- RANK jumps from 2 to 6 after the tie, DENSE_RANK continues with 3.
SELECT dept_id, COUNT(*) AS headcount,
       ROW_NUMBER() OVER (ORDER BY COUNT(*) DESC) AS row_num,
       RANK()       OVER (ORDER BY COUNT(*) DESC) AS rnk,
       DENSE_RANK() OVER (ORDER BY COUNT(*) DESC) AS dense_rnk
FROM Employees GROUP BY dept_id;

-- 10.1 fallback for Example 1 (RANK = 1 + number of salaries greater than mine)
SELECT e.emp_name, e.salary, 1 + (SELECT COUNT(*) FROM Employees x WHERE x.salary > e.salary) AS rnk
FROM Employees e ORDER BY rnk;

-- ================================================================
-- Value functions - LAG / LEAD
--   LAG(col)  - value from the PREVIOUS row in the window
--   LEAD(col) - value from the NEXT row in the window
-- ================================================================
-- Example 1: in hiring order, who was hired just before and just after each employee
SELECT emp_name, hire_date,
       LAG(emp_name)  OVER (ORDER BY hire_date) AS hired_before,
       LEAD(emp_name) OVER (ORDER BY hire_date) AS hired_after
FROM Employees;

-- Example 2: salary gap to the next higher-paid person in the same department
SELECT emp_name, dept_id, salary,
       LEAD(salary) OVER (PARTITION BY dept_id ORDER BY salary) - salary AS gap_to_next
FROM Employees;

-- ================================================================
-- NTILE(n) - splits the ordered rows into n roughly equal buckets
-- ================================================================
-- Example 1: divide employees into 4 salary quartiles (1 = top 25%)
SELECT emp_name, salary, NTILE(4) OVER (ORDER BY salary DESC) AS salary_quartile FROM Employees;

-- Example 2: split employees into 3 seniority groups by hire date (1 = earliest hires)
SELECT emp_name, hire_date, NTILE(3) OVER (ORDER BY hire_date) AS seniority_group FROM Employees;
