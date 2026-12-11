-- ============================================================
-- 21CSE562T SQL and NoSQL for Data Science
-- Unit 1 & 2 Tutorials - Database Setup
-- Schema: Company HR (Departments, Employees)
-- ============================================================

DROP DATABASE IF EXISTS company_hr;
CREATE DATABASE company_hr;
USE company_hr;

-- ---------------------------------------------
-- Departments table
-- ---------------------------------------------
CREATE TABLE Departments (
    dept_id     INT PRIMARY KEY,
    dept_name   VARCHAR(50) NOT NULL UNIQUE,
    location    VARCHAR(50) DEFAULT 'Chennai'
);

-- ---------------------------------------------
-- Employees table
-- ---------------------------------------------
CREATE TABLE Employees (
    emp_id      INT PRIMARY KEY,
    emp_name    VARCHAR(50) NOT NULL,
    gender      CHAR(1) CHECK (gender IN ('M','F')),
    dob         DATE,
    hire_date   DATE NOT NULL,
    salary      DECIMAL(10,2) CHECK (salary > 0),
    commission  DECIMAL(10,2) DEFAULT NULL,
    email       VARCHAR(100) UNIQUE,
    dept_id     INT,
    FOREIGN KEY (dept_id) REFERENCES Departments(dept_id)
);

-- ---------------------------------------------
-- Sample data
-- ---------------------------------------------
INSERT INTO Departments (dept_id, dept_name, location) VALUES
(10, 'Computing',   'Chennai'),
(20, 'DSBS',        'Chennai'),
(30, 'HR',          'Bengaluru'),
(40, 'Finance',     'Mumbai'),
(50, 'Marketing',   'Delhi');

INSERT INTO Employees (emp_id, emp_name, gender, dob, hire_date, salary, commission, email, dept_id) VALUES
(101, 'arun kumar',      'M', '1998-05-14', '2021-06-01', 55000.00, NULL,     'arun.kumar@corp.com',      10),
(102, 'Divya Sharma',    'F', '1997-11-23', '2020-03-15', 62000.00, 3500.00,  'divya.sharma@corp.com',    10),
(103, 'ROHAN VERMA',     'M', '1999-01-09', '2022-08-19', 48000.00, NULL,     'rohan.verma@corp.com',     20),
(104, 'Priya Nair',      'F', '1996-07-30', '2019-01-10', 71000.00, 5000.00,  'priya.nair@corp.com',      20),
(105, 'sanjay Gupta',    'M', '2000-03-17', '2023-02-01', 40000.00, NULL,     'sanjay.gupta@corp.com',    20),
(106, 'Meena Iyer',      'F', '1995-09-05', '2018-11-21', 85000.00, 7000.00,  'meena.iyer@corp.com',      30),
(107, 'Kiran Rao',       'M', '1998-12-01', '2021-09-09', 53000.00, NULL,     'kiran.rao@corp.com',       30),
(108, 'Anita Desai',     'F', '1994-04-22', '2017-05-30', 91000.00, 8500.00,  'anita.desai@corp.com',     40),
(109, 'Vikram Singh',    'M', '1999-08-08', '2022-01-14', 46000.00, NULL,     'vikram.singh@corp.com',    40),
(110, 'Neha Joshi',      'F', '1997-02-27', '2020-07-07', 58000.00, 2500.00,  'neha.joshi@corp.com',      50),
(111, 'Suresh Babu',     'M', '1996-10-19', '2019-12-12', 64000.00, NULL,     'suresh.babu@corp.com',     50),
(112, 'Lakshmi Menon',   'F', '2000-06-15', '2023-06-20', 39000.00, NULL,     'lakshmi.menon@corp.com',   NULL);
