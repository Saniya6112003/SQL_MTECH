-- Topic: Number Functions - ROUND, TRUNC, FLOOR, CEIL
-- Single row functions return ONE result for EVERY row they are applied to.
-- TRUNC is the Oracle name; the MySQL equivalent used here is TRUNCATE(n, d).
-- Unit 2 - SQL Functions
-- Run 00_setup.sql first to create the company_hr schema.
USE company_hr;

-- ================================================================
-- ROUND(n, d) - rounds n to d decimal places (5 and above rounds up)
-- A negative d rounds to the left of the decimal point:
--   d = -2 -> nearest hundred, d = -3 -> nearest thousand.
-- ================================================================
-- Example 1: literal values - positive, zero and negative decimal places
SELECT ROUND(1234.5678, 2) AS two_dp, ROUND(1234.5678, 0) AS zero_dp, ROUND(1234.5678, -2) AS nearest_hundred;

-- Example 2: monthly salary rounded to 2 decimals, and to the nearest thousand
SELECT emp_name, salary, salary / 12 AS raw_monthly, ROUND(salary / 12, 2) AS monthly_2dp, ROUND(salary / 12, -3) AS monthly_nearest_1000 FROM Employees;

-- ================================================================
-- TRUNCATE(n, d) - cuts off digits after d decimal places, NO rounding
-- ================================================================
-- Example 1: compare ROUND and TRUNCATE on the same value
SELECT ROUND(1234.5678, 2) AS rounded, TRUNCATE(1234.5678, 2) AS truncated, TRUNCATE(1234.5678, -2) AS truncated_hundreds;

-- Example 2: daily pay (salary / 30) - rounded vs truncated
SELECT emp_name, salary / 30 AS daily_raw, ROUND(salary / 30, 1) AS daily_rounded, TRUNCATE(salary / 30, 1) AS daily_truncated FROM Employees;

-- ================================================================
-- FLOOR(n) - largest integer <= n (always rounds DOWN)
-- CEIL(n)  - smallest integer >= n (always rounds UP); CEILING is a synonym
-- ================================================================
-- Example 1: positive and negative literals
-- Note for negatives: FLOOR(-4.3) = -5 (down), CEIL(-4.3) = -4 (up).
SELECT FLOOR(4.3) AS floor_pos, CEIL(4.3) AS ceil_pos, FLOOR(-4.3) AS floor_neg, CEIL(-4.3) AS ceil_neg;

-- Example 2: number of 7-day weeks each employee has worked
-- FLOOR = completed weeks, CEIL = weeks started (including the current partial week)
SELECT emp_name, hire_date,
       DATEDIFF(CURDATE(), hire_date) / 7        AS weeks_raw,
       FLOOR(DATEDIFF(CURDATE(), hire_date) / 7) AS completed_weeks,
       CEIL(DATEDIFF(CURDATE(), hire_date) / 7)  AS weeks_started
FROM Employees;

-- Bonus: all four functions side by side on the same value
SELECT 58.75 AS value, ROUND(58.75) AS round_val, TRUNCATE(58.75, 0) AS trunc_val, FLOOR(58.75) AS floor_val, CEIL(58.75) AS ceil_val;
