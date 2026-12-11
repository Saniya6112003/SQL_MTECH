-- Topic: Introduction to Joins; ER Diagram; Simple Join; Table Aliases
-- A JOIN combines rows from two or more tables using a related column,
-- usually a PRIMARY KEY in one table and a FOREIGN KEY in the other.
-- Unit 3 - Joins and Subqueries
-- Run 00_setup.sql, then 01_setup_unit3.sql, first.
USE company_hr;

-- ================================================================
-- ER Diagram of the company_hr schema
--
--   +---------------+          +----------------+          +-----------------+
--   | Departments   |          | Employees      |          | Salary_Grades   |
--   |---------------|          |----------------|          |-----------------|
--   | PK dept_id    |--1----N--| PK emp_id      |          | PK grade        |
--   |    dept_name  |          |    emp_name    |  salary  |    min_salary   |
--   |    location   |          |    salary      |- - - - ->|    max_salary   |
--   +---------------+          | FK dept_id     | BETWEEN  +-----------------+
--          |                   +----------------+   (no FK - range match)
--          | 1                         | 1
--          |                           |
--          | N                         | N
--   +---------------+          +----------------+
--   | Projects      |--1----N--| Emp_Projects   |
--   |---------------|          |----------------|
--   | PK project_id |          | PK,FK emp_id   |
--   |    proj_name  |          | PK,FK proj_id  |
--   | FK dept_id    |          |    role, hours |
--   +---------------+          +----------------+
--
--   Departments 1 : N Employees   (one department has many employees)
--   Departments 1 : N Projects    (one department owns many projects)
--   Employees   M : N Projects    (resolved through the Emp_Projects bridge table)
-- ================================================================

-- ================================================================
-- Why a join is needed
-- Employees stores only dept_id; the department NAME lives in Departments.
-- ================================================================
-- Example 1: without a join we only see a number, not the department name
SELECT emp_name, dept_id FROM Employees;

-- Example 2: the name has to be looked up in a separate table
SELECT dept_id, dept_name FROM Departments;

-- ================================================================
-- Simple Join (Equi Join written with WHERE - the traditional syntax)
-- List both tables in FROM, and match the key columns in WHERE.
-- Only rows that have a match in BOTH tables are returned.
-- ================================================================
-- Example 1: employee name with department name
-- Lakshmi Menon (dept_id NULL) is missing - she has no matching department.
SELECT Employees.emp_name, Departments.dept_name FROM Employees, Departments WHERE Employees.dept_id = Departments.dept_id;

-- Example 2: the same join written with the modern JOIN ... ON syntax (preferred)
SELECT Employees.emp_name, Departments.dept_name, Departments.location
FROM Employees JOIN Departments ON Employees.dept_id = Departments.dept_id;

-- ================================================================
-- Table Aliases
-- A short name given to a table in FROM; used to:
--   * shorten long table names        (e -> Employees)
--   * remove ambiguity when the same column exists in both tables (dept_id)
--   * join a table to itself (self join, see Full_Outer_Cross_Joins.sql)
-- ================================================================
-- Example 1: aliases e and d; dept_id must be qualified because both tables have it
SELECT e.emp_id, e.emp_name, e.dept_id, d.dept_name FROM Employees e JOIN Departments d ON e.dept_id = d.dept_id;

-- Example 2 (expected error): unqualified dept_id is ambiguous
-- Error: "Column 'dept_id' in field list is ambiguous"
SELECT emp_name, dept_id, dept_name FROM Employees e JOIN Departments d ON e.dept_id = d.dept_id;

-- Bonus: aliases with the AS keyword (optional) for tables and columns
SELECT e.emp_name AS employee, d.dept_name AS department FROM Employees AS e JOIN Departments AS d ON e.dept_id = d.dept_id ORDER BY department, employee;
