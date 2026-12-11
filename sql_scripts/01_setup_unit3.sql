-- ============================================================
-- 21CSE562T SQL and NoSQL for Data Science
-- Unit 3 Tutorials (T7 - T9) - Additional Tables for Joins & Subqueries
-- Run 00_setup.sql FIRST, then this script.
-- Adds: Salary_Grades, Projects, Emp_Projects
--       + one department with no employees (for outer join examples)
-- Safe to re-run: it drops and recreates only the tables it owns.
-- ============================================================

USE company_hr;

DROP TABLE IF EXISTS Emp_Projects;
DROP TABLE IF EXISTS Projects;
DROP TABLE IF EXISTS Salary_Grades;
DELETE FROM Departments WHERE dept_id = 70;

-- ---------------------------------------------
-- A department that has NO employees yet.
-- Lets LEFT/RIGHT/FULL OUTER JOIN examples show an unmatched department,
-- just as Lakshmi Menon (dept_id NULL) is an unmatched employee.
-- ---------------------------------------------
INSERT INTO Departments (dept_id, dept_name, location) VALUES (70, 'Research', 'Hyderabad');

-- ---------------------------------------------
-- Salary_Grades - has NO common column with Employees.
-- Joined using a range condition (non-equi join):
--   Employees.salary BETWEEN min_salary AND max_salary
-- ---------------------------------------------
CREATE TABLE Salary_Grades (
    grade       CHAR(1) PRIMARY KEY,
    min_salary  DECIMAL(10,2) NOT NULL,
    max_salary  DECIMAL(10,2) NOT NULL
);

-- ---------------------------------------------
-- Projects - each project is owned by one department
-- ---------------------------------------------
CREATE TABLE Projects (
    project_id    INT PRIMARY KEY,
    project_name  VARCHAR(50) NOT NULL,
    dept_id       INT,
    budget        DECIMAL(12,2),
    start_date    DATE,
    FOREIGN KEY (dept_id) REFERENCES Departments(dept_id)
);

-- ---------------------------------------------
-- Emp_Projects - bridge (junction) table for the many-to-many
-- relationship: one employee can work on many projects and
-- one project can have many employees.
-- ---------------------------------------------
CREATE TABLE Emp_Projects (
    emp_id      INT,
    project_id  INT,
    role        VARCHAR(30),
    hours       INT,
    PRIMARY KEY (emp_id, project_id),
    FOREIGN KEY (emp_id) REFERENCES Employees(emp_id),
    FOREIGN KEY (project_id) REFERENCES Projects(project_id)
);

-- ---------------------------------------------
-- Sample data
-- ---------------------------------------------
INSERT INTO Salary_Grades (grade, min_salary, max_salary) VALUES
('A', 30000.00, 44999.99),
('B', 45000.00, 59999.99),
('C', 60000.00, 74999.99),
('D', 75000.00, 99999.99);

INSERT INTO Projects (project_id, project_name, dept_id, budget, start_date) VALUES
(201, 'Payroll Revamp',  40,  500000.00, '2025-01-15'),
(202, 'Campus Portal',   10,  800000.00, '2024-07-01'),
(203, 'Data Lake',       20, 1200000.00, '2025-03-10'),
(204, 'Hiring Drive',    30,  300000.00, '2025-06-01'),
(205, 'Brand Refresh',   50,  450000.00, '2024-11-20'),
(206, 'AI Chatbot',      10,  950000.00, '2026-02-01');   -- no employees assigned yet

-- Employees 111 (Suresh Babu) and 112 (Lakshmi Menon) are on no project.
-- 104 (Priya, dept 20) and 101 (Arun, dept 10) also work on another department's project.
INSERT INTO Emp_Projects (emp_id, project_id, role, hours) VALUES
(101, 202, 'Developer',  120),
(101, 203, 'Developer',   60),
(102, 202, 'Lead',       160),
(103, 203, 'Analyst',    140),
(104, 203, 'Lead',       180),
(104, 202, 'Consultant',  40),
(105, 203, 'Analyst',     90),
(106, 204, 'Lead',       100),
(107, 204, 'Recruiter',   80),
(108, 201, 'Lead',       150),
(109, 201, 'Analyst',    110),
(110, 205, 'Lead',       130);
