-- Topic: Date Functions with Examples
-- Builds on T2 (CURDATE, NOW, YEAR, MONTH, DATEDIFF, DATE_FORMAT) with
-- date arithmetic and date-part functions.
-- Results that use CURDATE() change depending on the day the script is run.
-- Unit 2 - SQL Functions
-- Run 00_setup.sql first to create the company_hr schema.
USE company_hr;

-- ================================================================
-- DATE_ADD(date, INTERVAL n unit) - add days / months / years to a date
-- ================================================================
-- Example 1: probation ends 90 days after the hire date
SELECT emp_name, hire_date, DATE_ADD(hire_date, INTERVAL 90 DAY) AS probation_end FROM Employees;

-- Example 2: first appraisal 6 months after joining, retirement at age 60
SELECT emp_name, hire_date, DATE_ADD(hire_date, INTERVAL 6 MONTH) AS first_appraisal,
       dob, DATE_ADD(dob, INTERVAL 60 YEAR) AS retirement_date
FROM Employees;

-- ================================================================
-- DATE_SUB(date, INTERVAL n unit) - subtract an interval from a date
-- ================================================================
-- Example 1: offer letter sent 30 days before the hire date
SELECT emp_name, hire_date, DATE_SUB(hire_date, INTERVAL 30 DAY) AS offer_letter_date FROM Employees;

-- Example 2: employees hired in the last 5 years (hire_date after today minus 5 years)
SELECT emp_name, hire_date FROM Employees WHERE hire_date >= DATE_SUB(CURDATE(), INTERVAL 5 YEAR);

-- ================================================================
-- MONTHNAME / DAYNAME / DAYOFWEEK - names and numbers of date parts
-- DAYOFWEEK returns 1 = Sunday ... 7 = Saturday.
-- ================================================================
-- Example 1: month and weekday on which each employee joined
SELECT emp_name, hire_date, MONTHNAME(hire_date) AS hire_month, DAYNAME(hire_date) AS hire_weekday FROM Employees;

-- Example 2: employees who joined on a weekend (Sunday = 1 or Saturday = 7)
SELECT emp_name, hire_date, DAYNAME(hire_date) AS hire_weekday FROM Employees WHERE DAYOFWEEK(hire_date) IN (1, 7);

-- ================================================================
-- LAST_DAY / TIMESTAMPDIFF
-- LAST_DAY(date)                 - last date of that month (useful for payroll)
-- TIMESTAMPDIFF(unit, d1, d2)    - difference d2 - d1 in YEAR / MONTH / DAY
-- ================================================================
-- Example 1: first salary is credited on the last day of the joining month
SELECT emp_name, hire_date, LAST_DAY(hire_date) AS first_salary_date FROM Employees;

-- Example 2: age and experience in completed years
-- (DATEDIFF only gives days; TIMESTAMPDIFF gives whole years/months directly)
SELECT emp_name, dob, TIMESTAMPDIFF(YEAR, dob, CURDATE()) AS age_years,
       hire_date, TIMESTAMPDIFF(MONTH, hire_date, CURDATE()) AS experience_months
FROM Employees;
