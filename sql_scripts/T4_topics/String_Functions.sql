-- Topic: String Functions - UPPER, LOWER, INSTR, SUBSTR, LTRIM, RTRIM, CONCAT
-- The sample data has names in mixed case on purpose ('arun kumar', 'ROHAN VERMA',
-- 'sanjay Gupta') so the effect of the case functions is visible.
-- Unit 2 - SQL Functions
-- Run 00_setup.sql first to create the company_hr schema.
USE company_hr;

-- ================================================================
-- UPPER / LOWER - change the case of a string
-- ================================================================
-- Example 1: show each name in upper and lower case
SELECT emp_name, UPPER(emp_name) AS upper_name, LOWER(emp_name) AS lower_name FROM Employees;

-- Example 2: case-insensitive search - convert both sides to the same case
-- so 'ROHAN VERMA' is found even though the search text is lower case.
SELECT emp_id, emp_name FROM Employees WHERE LOWER(emp_name) = 'rohan verma';

-- ================================================================
-- INSTR(string, substring) - position of the first occurrence (1-based)
-- Returns 0 if the substring is not found.
-- ================================================================
-- Example 1: position of '@' in each email
SELECT email, INSTR(email, '@') AS at_position FROM Employees;

-- Example 2: position of the space between first and last name
SELECT emp_name, INSTR(emp_name, ' ') AS space_position FROM Employees;

-- ================================================================
-- SUBSTR(string, start, length) - extract part of a string
-- If length is omitted, everything from start to the end is returned.
-- ================================================================
-- Example 1: username = text BEFORE '@', domain = text AFTER '@'
SELECT email,
       SUBSTR(email, 1, INSTR(email, '@') - 1) AS username,
       SUBSTR(email, INSTR(email, '@') + 1)    AS domain
FROM Employees;

-- Example 2: first name = text before the space; initials = first letter of each word
SELECT emp_name,
       SUBSTR(emp_name, 1, INSTR(emp_name, ' ') - 1) AS first_name,
       CONCAT(UPPER(SUBSTR(emp_name, 1, 1)), UPPER(SUBSTR(emp_name, INSTR(emp_name, ' ') + 1, 1))) AS initials
FROM Employees;

-- ================================================================
-- LTRIM / RTRIM - remove leading / trailing spaces (TRIM removes both)
-- The brackets [ ] are added only to make the spaces visible in the output.
-- ================================================================
-- Example 1: literal string with spaces on both sides
SELECT CONCAT('[', '   SQL Tutorial   ', ']')        AS original,
       CONCAT('[', LTRIM('   SQL Tutorial   '), ']') AS after_ltrim,
       CONCAT('[', RTRIM('   SQL Tutorial   '), ']') AS after_rtrim,
       CONCAT('[', TRIM('   SQL Tutorial   '), ']')  AS after_trim;

-- Example 2: LENGTH shows how many characters each function removed
SELECT LENGTH('   SQL   ') AS original_len, LENGTH(LTRIM('   SQL   ')) AS ltrim_len,
       LENGTH(RTRIM('   SQL   ')) AS rtrim_len, LENGTH(TRIM('   SQL   ')) AS trim_len;

-- ================================================================
-- CONCAT(str1, str2, ...) - join strings together
-- Note: in MySQL, CONCAT returns NULL if ANY argument is NULL.
-- ================================================================
-- Example 1: build a readable label from several columns
SELECT CONCAT(emp_name, ' (ID: ', emp_id, ') earns Rs. ', salary) AS employee_label FROM Employees;

-- Example 2: CONCAT with a NULL column - commission is NULL for some employees,
-- so the whole result becomes NULL for them.
SELECT emp_name, commission, CONCAT(emp_name, ' gets commission ', commission) AS commission_label FROM Employees;

-- Bonus: fix inconsistent name case - first letter upper, rest lower
SELECT emp_name, CONCAT(UPPER(SUBSTR(emp_name, 1, 1)), LOWER(SUBSTR(emp_name, 2))) AS cleaned_name FROM Employees;
