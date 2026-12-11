-- Topic: SQL Constraints in Use - NOT NULL, UNIQUE, PRIMARY KEY, FOREIGN KEY, CHECK, DEFAULT
-- Demonstrates each constraint being enforced on the existing Employees/Departments
-- tables (defined in 00_setup.sql). The violation queries are EXPECTED to fail -
-- that failure is the point: it proves the constraint is active.
-- Unit 1 - SQL Fundamentals
-- Run 00_setup.sql first to create the company_hr schema.
USE company_hr;

-- Inspect the constraints already defined on Employees
SELECT COLUMN_NAME, IS_NULLABLE, COLUMN_KEY, COLUMN_DEFAULT
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'company_hr' AND TABLE_NAME = 'Employees';

-- ================================================================
-- NOT NULL
-- ================================================================
-- Example 1 (expected error): emp_name is NOT NULL
INSERT INTO Employees (emp_id, emp_name, gender, dob, hire_date, salary, dept_id)
VALUES (201, NULL, 'M', '2000-01-01', '2024-01-01', 30000, 10);

-- Example 2 (expected error): hire_date is NOT NULL, omitted here
INSERT INTO Employees (emp_id, emp_name, gender, dob, salary, dept_id)
VALUES (202, 'Test User', 'M', '2000-01-01', 30000, 10);

-- ================================================================
-- UNIQUE
-- ================================================================
-- Example 1 (expected error): duplicate email (Employees.email is UNIQUE)
INSERT INTO Employees (emp_id, emp_name, gender, dob, hire_date, salary, email, dept_id)
VALUES (203, 'Duplicate Email', 'M', '2000-01-01', '2024-01-01', 30000, 'arun.kumar@corp.com', 10);

-- Example 2 (expected error): duplicate dept_name (Departments.dept_name is UNIQUE)
INSERT INTO Departments (dept_id, dept_name) VALUES (60, 'Computing');

-- ================================================================
-- PRIMARY KEY
-- ================================================================
-- Example 1 (expected error): dept_id 10 already exists
INSERT INTO Departments (dept_id, dept_name) VALUES (10, 'Duplicate Dept');

-- Example 2 (expected error): emp_id 101 already exists
INSERT INTO Employees (emp_id, emp_name, gender, dob, hire_date, salary, dept_id)
VALUES (101, 'Duplicate Emp', 'M', '2000-01-01', '2024-01-01', 30000, 10);

-- ================================================================
-- FOREIGN KEY
-- ================================================================
-- Example 1 (expected error): dept_id 999 does not exist in Departments
INSERT INTO Employees (emp_id, emp_name, gender, dob, hire_date, salary, dept_id)
VALUES (204, 'FK Test', 'M', '2000-01-01', '2024-01-01', 30000, 999);

-- Example 2 (expected error): can't delete a Department that Employees still reference
DELETE FROM Departments WHERE dept_id = 10;

-- ================================================================
-- CHECK
-- ================================================================
-- Example 1 (expected error): gender must be 'M' or 'F'
INSERT INTO Employees (emp_id, emp_name, gender, dob, hire_date, salary, dept_id)
VALUES (205, 'Check Test', 'X', '2000-01-01', '2024-01-01', 30000, 10);

-- Example 2 (expected error): salary must be > 0
INSERT INTO Employees (emp_id, emp_name, gender, dob, hire_date, salary, dept_id)
VALUES (206, 'Check Test 2', 'M', '2000-01-01', '2024-01-01', -5000, 10);

-- ================================================================
-- DEFAULT (these two succeed - showing the default value take effect)
-- ================================================================
-- Example 1: Departments.location defaults to 'Chennai'
INSERT INTO Departments (dept_id, dept_name) VALUES (61, 'Support');
SELECT * FROM Departments WHERE dept_id = 61;

-- Example 2: Employees.commission defaults to NULL when omitted
INSERT INTO Employees (emp_id, emp_name, gender, dob, hire_date, salary, dept_id)
VALUES (207, 'Default Test', 'F', '2000-01-01', '2024-01-01', 35000, 20);
SELECT emp_name, commission FROM Employees WHERE emp_id = 207;

-- Cleanup - remove the rows created by the DEFAULT examples
DELETE FROM Employees WHERE emp_id = 207;
DELETE FROM Departments WHERE dept_id = 61;
