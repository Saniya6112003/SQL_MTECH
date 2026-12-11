-- Topic: Group (Aggregate) Functions - COUNT, AVG, MAX, MIN, SUM
-- A single row function returns one value PER ROW (e.g. UPPER).
-- A group function takes MANY rows and returns ONE value for the whole set.
-- All group functions IGNORE NULL values, except COUNT(*).
-- Unit 2 - SQL Functions
-- Run 00_setup.sql first to create the company_hr schema.
USE company_hr;

-- ================================================================
-- COUNT
--   COUNT(*)              - counts all rows (NULLs included)
--   COUNT(column)         - counts rows where the column is NOT NULL
--   COUNT(DISTINCT col)   - counts unique non-NULL values
-- ================================================================
-- Example 1: the three forms of COUNT on the same table
-- 12 employees in total, but fewer have a commission, and fewer distinct departments.
SELECT COUNT(*) AS total_employees, COUNT(commission) AS with_commission, COUNT(DISTINCT dept_id) AS distinct_departments FROM Employees;

-- Example 2: COUNT with a WHERE filter - female employees earning above 50000
SELECT COUNT(*) AS female_above_50k FROM Employees WHERE gender = 'F' AND salary > 50000;

-- ================================================================
-- SUM and AVG - total and average of a numeric column
-- ================================================================
-- Example 1: total and average salary of the company
SELECT SUM(salary) AS total_salary, AVG(salary) AS avg_salary, ROUND(AVG(salary), 2) AS avg_salary_rounded FROM Employees;

-- Example 2: AVG ignores NULLs - average commission of those who earn it,
-- vs. average across ALL employees (treating NULL as 0)
SELECT AVG(commission) AS avg_of_earners, AVG(COALESCE(commission, 0)) AS avg_of_everyone FROM Employees;

-- ================================================================
-- MAX and MIN - largest and smallest value (works on numbers, dates and text)
-- ================================================================
-- Example 1: highest and lowest salary, and the gap between them
SELECT MAX(salary) AS highest_salary, MIN(salary) AS lowest_salary, MAX(salary) - MIN(salary) AS salary_gap FROM Employees;

-- Example 2: MAX / MIN on dates and strings
-- MIN(hire_date) = longest-serving employee's join date; MIN(emp_name) = first alphabetically
SELECT MIN(hire_date) AS earliest_hire, MAX(hire_date) AS latest_hire, MIN(emp_name) AS first_name_alpha, MAX(emp_name) AS last_name_alpha FROM Employees;

-- Bonus: all five group functions in one query
SELECT COUNT(*) AS emp_count, SUM(salary) AS total, AVG(salary) AS average, MAX(salary) AS maximum, MIN(salary) AS minimum FROM Employees;
