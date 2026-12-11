-- Topic: Correlated Subqueries in UPDATE and DELETE
-- A correlated subquery can decide, row by row, which rows to change.
-- Uses a scratch copy of Employees so the shared data (used by the other
-- tutorials) is left untouched.
-- MySQL restriction: you cannot UPDATE/DELETE a table and SELECT from the
-- SAME table in a subquery. The workaround used here is to read from the
-- original Employees table while modifying the copy.
-- Unit 3 - Joins and Subqueries
-- Run 00_setup.sql, then 01_setup_unit3.sql, first.
USE company_hr;

DROP TABLE IF EXISTS Emp_Copy;
CREATE TABLE Emp_Copy AS SELECT emp_id, emp_name, dept_id, salary FROM Employees;
SELECT * FROM Emp_Copy;

-- ================================================================
-- Correlated UPDATE
-- ================================================================
-- Example 1: give a 10% raise to everyone earning below their department's average
UPDATE Emp_Copy c
SET c.salary = c.salary * 1.10
WHERE c.salary < (SELECT AVG(e.salary) FROM Employees e WHERE e.dept_id = c.dept_id);
SELECT * FROM Emp_Copy;

-- Example 2: add a project_hours column and fill it from Emp_Projects for each employee
ALTER TABLE Emp_Copy ADD COLUMN project_hours INT;
UPDATE Emp_Copy c
SET c.project_hours = (SELECT COALESCE(SUM(ep.hours), 0) FROM Emp_Projects ep WHERE ep.emp_id = c.emp_id);
SELECT * FROM Emp_Copy;

-- ================================================================
-- Correlated DELETE
-- ================================================================
-- Example 1: remove employees who are not assigned to any project
DELETE FROM Emp_Copy
WHERE NOT EXISTS (SELECT 1 FROM Emp_Projects ep WHERE ep.emp_id = Emp_Copy.emp_id);
SELECT * FROM Emp_Copy;

-- Example 2: remove employees whose department is located in Chennai
-- (the subquery looks up the location of each row's own department)
DELETE FROM Emp_Copy
WHERE EXISTS (SELECT 1 FROM Departments d WHERE d.dept_id = Emp_Copy.dept_id AND d.location = 'Chennai');
SELECT * FROM Emp_Copy;

-- Cleanup
DROP TABLE Emp_Copy;
