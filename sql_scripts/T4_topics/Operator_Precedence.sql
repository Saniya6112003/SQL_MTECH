-- Topic: Operator Precedence
-- When an expression has several operators, SQL evaluates them in a fixed order
-- (highest first):
--   1. ( )                    parentheses
--   2. *  /  DIV  %           multiplication, division, modulus
--   3. +  -                   addition, subtraction
--   4. =  <>  <  >  <=  >=  LIKE  IN  BETWEEN  IS NULL   comparison
--   5. NOT
--   6. AND
--   7. OR
-- Operators of the same level are evaluated left to right.
-- Unit 2 - SQL Functions
-- Run 00_setup.sql first to create the company_hr schema.
USE company_hr;

-- ================================================================
-- Arithmetic precedence (* and / before + and -)
-- ================================================================
-- Example 1: without brackets, commission * 12 is computed first, then added to salary.
-- Note: any arithmetic with NULL gives NULL, so employees with no commission show NULL.
SELECT emp_name, salary, commission, salary + commission * 12 AS without_brackets FROM Employees;

-- Example 2: brackets force the addition first - (salary + commission) is multiplied by 12.
-- Compare the two columns: same operators, different order, different answer.
SELECT emp_name, salary, commission,
       salary + commission * 12   AS without_brackets,
       (salary + commission) * 12 AS with_brackets
FROM Employees WHERE commission IS NOT NULL;

-- ================================================================
-- Logical precedence (AND is evaluated before OR)
-- ================================================================
-- Example 1: read as  dept_id = 10 OR (dept_id = 20 AND salary > 60000)
-- All of dept 10 is returned, but only the high earners of dept 20.
SELECT emp_name, dept_id, salary FROM Employees WHERE dept_id = 10 OR dept_id = 20 AND salary > 60000;

-- Example 2: brackets change the meaning to (dept 10 or 20) AND salary > 60000
-- Now the salary filter applies to both departments.
SELECT emp_name, dept_id, salary FROM Employees WHERE (dept_id = 10 OR dept_id = 20) AND salary > 60000;

-- Bonus: precedence on literal values (no table needed)
SELECT 10 + 5 * 2 AS result1, (10 + 5) * 2 AS result2, 20 - 6 / 2 AS result3, (20 - 6) / 2 AS result4;
