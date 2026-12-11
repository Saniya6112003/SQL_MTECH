-- Topic: DBMS Concepts and Relational Database Management System
-- A "relation" is just a table; relations link to each other via keys
-- (here, Employees.dept_id links to Departments.dept_id).
-- Unit 1 - SQL Fundamentals
USE company_hr;

-- Example 1: Structure of the Departments relation
DESCRIBE Departments;

-- Example 2: Structure of the Employees relation (linked to Departments via dept_id)
DESCRIBE Employees;
