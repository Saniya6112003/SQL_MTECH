-- Topic: Data and Types of Data
-- Unit 1 - SQL Fundamentals
USE company_hr;

-- Example 1: Literal values showing common SQL data types
SELECT 101 AS int_value, 'Hello SQL' AS string_value, 55000.75 AS decimal_value, CURDATE() AS date_value, TRUE AS boolean_value;

-- Example 2: CAST() to explicitly show/convert data types
SELECT CAST('2026-08-14' AS DATE) AS as_date, CAST('123' AS UNSIGNED) AS as_integer, CAST(45.6789 AS DECIMAL(5,2)) AS as_decimal;
