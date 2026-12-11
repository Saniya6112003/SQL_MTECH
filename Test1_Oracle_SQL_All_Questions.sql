/*
SQL AND NOSQL FOR DATA SCIENCE — TEST 1
Oracle SQL implementation for Questions 1–7

HOW TO USE:
1. Open an Oracle SQL worksheet/compiler that supports multiple statements.
2. Run the SETUP statements (CREATE TABLE and INSERT) first.
3. Run each labeled QUERY section to see its result.
4. Run this in a clean schema, or remove existing tables first if you have run it before.

Notes:
- NUMBER and VARCHAR2 are used for Oracle.
- BANK_TRANSACTION is used instead of a table named TRANSACTION to avoid naming conflicts.
- The Q5(c) “every project” query uses NOT EXISTS, which expresses the requirement directly.
*/

/* ============================================================
   QUESTION 1 — HOSPITAL DATABASE
   ============================================================ */

-- Q1 setup: tables and key/check constraints
CREATE TABLE PATIENT (
    Patient_ID   NUMBER(10) CONSTRAINT pk_patient PRIMARY KEY,
    Patient_Name VARCHAR2(50) NOT NULL,
    Age          NUMBER(3) CONSTRAINT chk_patient_age CHECK (Age >= 0),
    City         VARCHAR2(30)
);

CREATE TABLE DOCTOR (
    Doctor_ID     NUMBER(10) CONSTRAINT pk_doctor PRIMARY KEY,
    Doctor_Name   VARCHAR2(50) NOT NULL,
    Specialization VARCHAR2(50)
);

CREATE TABLE APPOINTMENT (
    App_ID           NUMBER(10) CONSTRAINT pk_appointment PRIMARY KEY,
    Patient_ID       NUMBER(10) NOT NULL,
    Doctor_ID        NUMBER(10) NOT NULL,
    Appointment_Date DATE,
    Fee              NUMBER(10,2) CONSTRAINT chk_appointment_fee CHECK (Fee >= 0),
    CONSTRAINT fk_appointment_patient FOREIGN KEY (Patient_ID) REFERENCES PATIENT(Patient_ID),
    CONSTRAINT fk_appointment_doctor  FOREIGN KEY (Doctor_ID)  REFERENCES DOCTOR(Doctor_ID)
);

CREATE TABLE MEDICINE (
    Medicine_ID   NUMBER(10) CONSTRAINT pk_medicine PRIMARY KEY,
    Medicine_Name VARCHAR2(60) NOT NULL,
    Price         NUMBER(10,2) CONSTRAINT chk_medicine_price CHECK (Price >= 0)
);

CREATE TABLE PRESCRIPTION (
    App_ID      NUMBER(10),
    Medicine_ID NUMBER(10),
    Quantity    NUMBER(5) CONSTRAINT chk_prescription_qty CHECK (Quantity > 0),
    CONSTRAINT pk_prescription PRIMARY KEY (App_ID, Medicine_ID),
    CONSTRAINT fk_prescription_appointment FOREIGN KEY (App_ID) REFERENCES APPOINTMENT(App_ID),
    CONSTRAINT fk_prescription_medicine    FOREIGN KEY (Medicine_ID) REFERENCES MEDICINE(Medicine_ID)
);

-- Q1 setup: sample records
INSERT INTO PATIENT VALUES (1, 'Aarav Patel', 24, 'Chennai');
INSERT INTO PATIENT VALUES (2, 'Meera Nair', 31, 'Chennai');
INSERT INTO PATIENT VALUES (3, 'Rahul Singh', 45, 'Bengaluru');
INSERT INTO PATIENT VALUES (4, 'Nisha Rao', 28, 'Mumbai');

INSERT INTO DOCTOR VALUES (101, 'Dr Asha Menon', 'Cardiology');
INSERT INTO DOCTOR VALUES (102, 'Dr Vivek Rao', 'Neurology');
INSERT INTO DOCTOR VALUES (103, 'Dr Priya Shah', 'Cardiology');
INSERT INTO DOCTOR VALUES (104, 'Dr Kiran Das', 'Dermatology');

INSERT INTO MEDICINE VALUES (201, 'Paracetamol', 25.00);
INSERT INTO MEDICINE VALUES (202, 'Amoxicillin', 80.00);
INSERT INTO MEDICINE VALUES (203, 'Cetirizine', 35.00);
INSERT INTO MEDICINE VALUES (204, 'Vitamin D', 120.00);

INSERT INTO APPOINTMENT VALUES (1001, 1, 101, DATE '2026-09-01', 500.00);
INSERT INTO APPOINTMENT VALUES (1002, 1, 102, DATE '2026-09-02', 700.00);
INSERT INTO APPOINTMENT VALUES (1003, 2, 101, DATE '2026-09-03', 500.00);
INSERT INTO APPOINTMENT VALUES (1004, 2, 103, DATE '2026-09-04', 600.00);
INSERT INTO APPOINTMENT VALUES (1005, 3, 102, DATE '2026-09-05', 700.00);
INSERT INTO APPOINTMENT VALUES (1006, 4, 102, DATE '2026-09-06', 650.00);

INSERT INTO PRESCRIPTION VALUES (1001, 201, 10);
INSERT INTO PRESCRIPTION VALUES (1002, 202, 5);
INSERT INTO PRESCRIPTION VALUES (1003, 201, 8);
INSERT INTO PRESCRIPTION VALUES (1005, 203, 4);

-- Q1(a): view the PATIENT and DOCTOR table records
SELECT * FROM PATIENT ORDER BY Patient_ID;
SELECT * FROM DOCTOR ORDER BY Doctor_ID;

-- Q1(b): highest-earning doctor in each specialization (ties are retained)
WITH doctor_earnings AS (
    SELECT d.Doctor_ID,
           d.Doctor_Name,
           d.Specialization,
           SUM(a.Fee) AS Total_Fee
    FROM DOCTOR d
    JOIN APPOINTMENT a ON a.Doctor_ID = d.Doctor_ID
    GROUP BY d.Doctor_ID, d.Doctor_Name, d.Specialization
)
SELECT de.Specialization, de.Doctor_Name, de.Total_Fee
FROM doctor_earnings de
WHERE de.Total_Fee = (
    SELECT MAX(de2.Total_Fee)
    FROM doctor_earnings de2
    WHERE de2.Specialization = de.Specialization
)
ORDER BY de.Specialization;

-- Q1(c): patients who visited doctors from more than one specialization
SELECT p.Patient_ID, p.Patient_Name
FROM PATIENT p
JOIN APPOINTMENT a ON a.Patient_ID = p.Patient_ID
JOIN DOCTOR d ON d.Doctor_ID = a.Doctor_ID
GROUP BY p.Patient_ID, p.Patient_Name
HAVING COUNT(DISTINCT d.Specialization) > 1;

-- Q1(d): medicines that have never been prescribed
SELECT m.Medicine_ID, m.Medicine_Name
FROM MEDICINE m
WHERE NOT EXISTS (
    SELECT 1
    FROM PRESCRIPTION pr
    WHERE pr.Medicine_ID = m.Medicine_ID
);

-- Q1(e): doctor(s) who handled the maximum number of appointments (ties retained)
WITH doctor_appointment_counts AS (
    SELECT Doctor_ID, COUNT(*) AS Appointment_Count
    FROM APPOINTMENT
    GROUP BY Doctor_ID
)
SELECT d.Doctor_ID, d.Doctor_Name, dac.Appointment_Count
FROM DOCTOR d
JOIN doctor_appointment_counts dac ON dac.Doctor_ID = d.Doctor_ID
WHERE dac.Appointment_Count = (
    SELECT MAX(Appointment_Count)
    FROM doctor_appointment_counts
);


/* ============================================================
   QUESTION 2 — OPERATOR PRECEDENCE (EMP TABLE)
   ============================================================ */

CREATE TABLE EMP (
    Emp_ID   NUMBER(10) CONSTRAINT pk_emp_q2 PRIMARY KEY,
    Emp_Name VARCHAR2(50) NOT NULL,
    Dept     VARCHAR2(20),
    Salary   NUMBER(10,2)
);

INSERT INTO EMP VALUES (1, 'Asha',   'DSBS', 65000);
INSERT INTO EMP VALUES (2, 'Bala',   'DSBS', 40000);
INSERT INTO EMP VALUES (3, 'Chitra', 'CSE',  55000);
INSERT INTO EMP VALUES (4, 'Deepak', 'CSE', 110000);
INSERT INTO EMP VALUES (5, 'Eshan',  'ECE',  70000);

-- Q2: intentionally incorrect for the intended requirement:
-- Because AND has higher precedence than OR, every CSE employee is returned.
SELECT *
FROM EMP
WHERE Dept = 'DSBS'
  AND Salary BETWEEN 50000 AND 100000
   OR Dept = 'CSE';

-- Q2: corrected query — both departments must satisfy the salary range
SELECT *
FROM EMP
WHERE (Dept = 'DSBS' OR Dept = 'CSE')
  AND Salary BETWEEN 50000 AND 100000;

-- Q2: equivalent use of IN
SELECT *
FROM EMP
WHERE Dept IN ('DSBS', 'CSE')
  AND Salary BETWEEN 50000 AND 100000;


/* ============================================================
   QUESTION 3 — UNIVERSITY DATABASE
   ============================================================ */

CREATE TABLE STUDENT (
    Student_ID   NUMBER(10) CONSTRAINT pk_student PRIMARY KEY,
    Student_Name VARCHAR2(50),
    Department   VARCHAR2(20) DEFAULT 'DSBS',
    Year         NUMBER(1),
    CGPA         NUMBER(4,2) CONSTRAINT chk_student_cgpa CHECK (CGPA >= 1)
);

CREATE TABLE COURSE (
    Course_ID   NUMBER(10) CONSTRAINT pk_course PRIMARY KEY,
    Course_Name VARCHAR2(60) NOT NULL,
    Credits     NUMBER(2),
    Department  VARCHAR2(20)
);

CREATE TABLE ENROLLMENT (
    Student_ID NUMBER(10),
    Course_ID  NUMBER(10),
    Marks      NUMBER(5,2),
    Grade      VARCHAR2(2),
    CONSTRAINT pk_enrollment PRIMARY KEY (Student_ID, Course_ID),
    CONSTRAINT fk_enrollment_student FOREIGN KEY (Student_ID) REFERENCES STUDENT(Student_ID),
    CONSTRAINT fk_enrollment_course  FOREIGN KEY (Course_ID) REFERENCES COURSE(Course_ID)
);

INSERT INTO STUDENT (Student_ID, Student_Name, Department, Year, CGPA)
VALUES (1, 'Asha Patel', 'DSBS', 2, 8.50);
INSERT INTO STUDENT (Student_ID, Student_Name, Department, Year, CGPA)
VALUES (2, 'Rahul Patel', 'CSE', 1, 9.20);
INSERT INTO STUDENT (Student_ID, Student_Name, Department, Year, CGPA)
VALUES (3, 'Priya Shah', 'DSBS', 2, 7.50);
INSERT INTO STUDENT (Student_ID, Student_Name, Department, Year, CGPA)
VALUES (4, 'Karan Patel', 'DSBS', 1, 9.50);
-- Department omitted deliberately to demonstrate DEFAULT 'DSBS'.
INSERT INTO STUDENT (Student_ID, Student_Name, Year, CGPA)
VALUES (5, 'Sameer Nair', 2, 8.00);

INSERT INTO COURSE VALUES (101, 'SQL Fundamentals', 4, 'DSBS');
INSERT INTO COURSE VALUES (102, 'Machine Learning', 3, 'DSBS');
INSERT INTO COURSE VALUES (103, 'Data Visualization', 2, 'CSE');

INSERT INTO ENROLLMENT VALUES (1, 101, 80, 'A');
INSERT INTO ENROLLMENT VALUES (2, 101, 90, 'A');
INSERT INTO ENROLLMENT VALUES (3, 101, 70, 'B');
INSERT INTO ENROLLMENT VALUES (1, 102, 70, 'B');
INSERT INTO ENROLLMENT VALUES (3, 102, 80, 'A');
INSERT INTO ENROLLMENT VALUES (5, 102, 90, 'A');
INSERT INTO ENROLLMENT VALUES (2, 103, 75, 'B');
INSERT INTO ENROLLMENT VALUES (4, 103, 85, 'A');
INSERT INTO ENROLLMENT VALUES (5, 103, 80, 'A');

-- Q3(a): display students and confirm default department for Student_ID 5
SELECT * FROM STUDENT ORDER BY Student_ID;

-- Q3(b): CGPA in range and name contains 'patel' (LOWER makes this case-insensitive)
SELECT *
FROM STUDENT
WHERE CGPA BETWEEN 7.5 AND 9.5
  AND LOWER(Student_Name) LIKE '%patel%';

-- Q3(c): number of students enrolled in each course
SELECT c.Course_ID, c.Course_Name, COUNT(e.Student_ID) AS Student_Count
FROM COURSE c
LEFT JOIN ENROLLMENT e ON e.Course_ID = c.Course_ID
GROUP BY c.Course_ID, c.Course_Name
ORDER BY c.Course_ID;

-- Q3(d): average marks obtained in each course
SELECT c.Course_ID, c.Course_Name, AVG(e.Marks) AS Average_Marks
FROM COURSE c
LEFT JOIN ENROLLMENT e ON e.Course_ID = c.Course_ID
GROUP BY c.Course_ID, c.Course_Name
ORDER BY c.Course_ID;

-- Q3(e): DSBS students whose marks equal the average for that course
SELECT s.Student_Name, c.Course_Name, e.Marks
FROM STUDENT s
JOIN ENROLLMENT e ON e.Student_ID = s.Student_ID
JOIN COURSE c ON c.Course_ID = e.Course_ID
WHERE s.Department = 'DSBS'
  AND e.Marks = (
      SELECT AVG(e2.Marks)
      FROM ENROLLMENT e2
      WHERE e2.Course_ID = e.Course_ID
  )
ORDER BY c.Course_Name, s.Student_Name;


/* ============================================================
   QUESTION 4 — BANKING DATABASE
   ============================================================ */

CREATE TABLE ACCOUNT (
    Account_No    NUMBER(10) CONSTRAINT pk_account PRIMARY KEY,
    Customer_Name VARCHAR2(50) NOT NULL,
    Account_Type  VARCHAR2(20) NOT NULL,
    Balance       NUMBER(12,2) CONSTRAINT chk_account_balance CHECK (Balance >= 0),
    Branch        VARCHAR2(50)
);

-- BANK_TRANSACTION represents the TRANSACTION table in the question.
CREATE TABLE BANK_TRANSACTION (
    Txn_ID    NUMBER(10) CONSTRAINT pk_bank_transaction PRIMARY KEY,
    Account_No NUMBER(10) NOT NULL,
    Txn_Type  VARCHAR2(20),
    Amount    NUMBER(12,2) CONSTRAINT chk_transaction_amount CHECK (Amount >= 0),
    Txn_Date  DATE,
    CONSTRAINT fk_transaction_account FOREIGN KEY (Account_No) REFERENCES ACCOUNT(Account_No)
);

INSERT INTO ACCOUNT VALUES (1001, 'Aarav Patel', 'Savings', 150000, 'Chennai');
INSERT INTO ACCOUNT VALUES (1002, 'Meera Nair',  'Current',  75000, 'Mumbai');
INSERT INTO ACCOUNT VALUES (1003, 'Karan Shah',  'Savings', 250000, 'Chennai');
INSERT INTO ACCOUNT VALUES (1004, 'Nisha Rao',   'Savings',  90000, 'Pune');

INSERT INTO BANK_TRANSACTION VALUES (5001, 1001, 'Credit', 250000, DATE '2024-08-15');
INSERT INTO BANK_TRANSACTION VALUES (5002, 1001, 'Debit',  310000, DATE '2025-03-15');
INSERT INTO BANK_TRANSACTION VALUES (5003, 1002, 'Credit', 450000, DATE '2024-11-20');
INSERT INTO BANK_TRANSACTION VALUES (5004, 1002, 'Debit',   80000, DATE '2025-02-10');
INSERT INTO BANK_TRANSACTION VALUES (5005, 1003, 'Credit', 200000, DATE '2025-04-01');
INSERT INTO BANK_TRANSACTION VALUES (5006, 1003, 'Debit',  100000, DATE '2025-03-31');
INSERT INTO BANK_TRANSACTION VALUES (5007, 1004, 'Credit',  15000, DATE '2023-07-31');

-- Q4(a): inspect the tables and their sample records
SELECT * FROM ACCOUNT ORDER BY Account_No;
SELECT * FROM BANK_TRANSACTION ORDER BY Txn_ID;

-- Q4(b): savings accounts with balance greater than 100000
SELECT *
FROM ACCOUNT
WHERE Account_Type = 'Savings'
  AND Balance > 100000;

-- Q4(c): total transaction amount for each account
SELECT Account_No, SUM(Amount) AS Total_Transaction_Amount
FROM BANK_TRANSACTION
GROUP BY Account_No
ORDER BY Account_No;

-- Q4(d): accounts whose total transaction amount exceeds 500000
SELECT Account_No, SUM(Amount) AS Total_Transaction_Amount
FROM BANK_TRANSACTION
GROUP BY Account_No
HAVING SUM(Amount) > 500000
ORDER BY Account_No;

-- Q4(e): transactions from August 2024 through March 2025, inclusive
-- Using < 1-Apr-2025 also includes all times on 31-Mar-2025 if DATE values contain times.
SELECT *
FROM BANK_TRANSACTION
WHERE Txn_Date >= DATE '2024-08-01'
  AND Txn_Date <  DATE '2025-04-01'
ORDER BY Txn_Date;


/* ============================================================
   QUESTION 5 — EMPLOYEE / DEPARTMENT / PROJECT DATABASE
   ============================================================ */

CREATE TABLE DEPARTMENT (
    Dept_ID   NUMBER(10) CONSTRAINT pk_department PRIMARY KEY,
    Dept_Name VARCHAR2(50) NOT NULL,
    Location  VARCHAR2(50)
);

CREATE TABLE EMPLOYEE (
    Emp_ID      NUMBER(10) CONSTRAINT pk_employee PRIMARY KEY,
    Emp_Name    VARCHAR2(50) NOT NULL,
    Dept_ID     NUMBER(10),
    Salary      NUMBER(12,2) CONSTRAINT chk_employee_salary CHECK (Salary >= 0),
    Joining_Date DATE,
    Manager_ID  NUMBER(10),
    CONSTRAINT fk_employee_department FOREIGN KEY (Dept_ID) REFERENCES DEPARTMENT(Dept_ID),
    CONSTRAINT fk_employee_manager FOREIGN KEY (Manager_ID) REFERENCES EMPLOYEE(Emp_ID)
);

CREATE TABLE PROJECT (
    Project_ID   NUMBER(10) CONSTRAINT pk_project PRIMARY KEY,
    Project_Name VARCHAR2(60) NOT NULL,
    Dept_ID      NUMBER(10),
    Budget       NUMBER(14,2),
    CONSTRAINT fk_project_department FOREIGN KEY (Dept_ID) REFERENCES DEPARTMENT(Dept_ID)
);

CREATE TABLE WORKS_ON (
    Emp_ID    NUMBER(10),
    Project_ID NUMBER(10),
    Hours     NUMBER(8,2) CONSTRAINT chk_work_hours CHECK (Hours >= 0),
    CONSTRAINT pk_works_on PRIMARY KEY (Emp_ID, Project_ID),
    CONSTRAINT fk_work_employee FOREIGN KEY (Emp_ID) REFERENCES EMPLOYEE(Emp_ID),
    CONSTRAINT fk_work_project FOREIGN KEY (Project_ID) REFERENCES PROJECT(Project_ID)
);

INSERT INTO DEPARTMENT VALUES (10, 'DSBS', 'Main Campus');
INSERT INTO DEPARTMENT VALUES (20, 'CSE',  'Main Campus');
INSERT INTO DEPARTMENT VALUES (30, 'ECE',  'West Campus');

-- Insert employees with NULL managers first, then their reports.
INSERT INTO EMPLOYEE VALUES (1, 'Ananya', 10, 900000, DATE '2020-01-10', NULL);
INSERT INTO EMPLOYEE VALUES (4, 'Dev',    20, 700000, DATE '2019-08-23', NULL);
INSERT INTO EMPLOYEE VALUES (7, 'Gita',   30, 1000000, DATE '2018-09-09', NULL);
INSERT INTO EMPLOYEE VALUES (2, 'Bhavesh',10, 800000, DATE '2021-03-15', 1);
INSERT INTO EMPLOYEE VALUES (3, 'Charu',  10, 600000, DATE '2022-06-01', 1);
INSERT INTO EMPLOYEE VALUES (5, 'Esha',   20, 500000, DATE '2022-02-02', 4);
INSERT INTO EMPLOYEE VALUES (6, 'Farhan', 20, 450000, DATE '2023-04-01', 4);
INSERT INTO EMPLOYEE VALUES (8, 'Hari',   30, 400000, DATE '2024-01-01', 7);

INSERT INTO PROJECT VALUES (100, 'DSBS Analytics',       10, 500000);
INSERT INTO PROJECT VALUES (101, 'Research Dashboard',   10, 350000);
INSERT INTO PROJECT VALUES (200, 'Database Migration',   20, 400000);
INSERT INTO PROJECT VALUES (201, 'Cloud Portal',         20, 600000);
INSERT INTO PROJECT VALUES (300, 'IoT Monitoring',       30, 450000);

INSERT INTO WORKS_ON VALUES (1, 100, 30);
INSERT INTO WORKS_ON VALUES (1, 101, 40);
INSERT INTO WORKS_ON VALUES (2, 100, 100);
INSERT INTO WORKS_ON VALUES (3, 100, 40);
INSERT INTO WORKS_ON VALUES (3, 101, 50);
INSERT INTO WORKS_ON VALUES (4, 200, 25);
INSERT INTO WORKS_ON VALUES (4, 201, 35);
INSERT INTO WORKS_ON VALUES (5, 200, 120);
INSERT INTO WORKS_ON VALUES (6, 200, 45);
INSERT INTO WORKS_ON VALUES (6, 201, 60);
INSERT INTO WORKS_ON VALUES (7, 300, 50);
INSERT INTO WORKS_ON VALUES (8, 300, 20);

-- Q5(a): employees whose salary exceeds the average salary of employees in Main Campus departments
SELECT e.Emp_Name, e.Salary
FROM EMPLOYEE e
WHERE e.Salary > (
    SELECT AVG(e2.Salary)
    FROM EMPLOYEE e2
    JOIN DEPARTMENT d ON d.Dept_ID = e2.Dept_ID
    WHERE d.Location = 'Main Campus'
)
ORDER BY e.Salary DESC;

-- Q5(b): department(s) with the highest average salary (ties retained)
SELECT d.Dept_ID, d.Dept_Name, AVG(e.Salary) AS Average_Salary
FROM DEPARTMENT d
JOIN EMPLOYEE e ON e.Dept_ID = d.Dept_ID
GROUP BY d.Dept_ID, d.Dept_Name
HAVING AVG(e.Salary) = (
    SELECT MAX(avg_salary)
    FROM (
        SELECT AVG(Salary) AS avg_salary
        FROM EMPLOYEE
        GROUP BY Dept_ID
    ) salary_by_dept
)
ORDER BY d.Dept_ID;

-- Q5(c): employees who work on EVERY project belonging to their own department
SELECT e.Emp_ID, e.Emp_Name, e.Dept_ID
FROM EMPLOYEE e
WHERE NOT EXISTS (
    SELECT 1
    FROM PROJECT p
    WHERE p.Dept_ID = e.Dept_ID
      AND NOT EXISTS (
          SELECT 1
          FROM WORKS_ON w
          WHERE w.Emp_ID = e.Emp_ID
            AND w.Project_ID = p.Project_ID
      )
)
ORDER BY e.Dept_ID, e.Emp_ID;

-- Q5(d): employee(s) with the maximum total hours across projects (ties retained)
WITH employee_hours AS (
    SELECT Emp_ID, SUM(Hours) AS Total_Hours
    FROM WORKS_ON
    GROUP BY Emp_ID
)
SELECT e.Emp_ID, e.Emp_Name, eh.Total_Hours
FROM employee_hours eh
JOIN EMPLOYEE e ON e.Emp_ID = eh.Emp_ID
WHERE eh.Total_Hours = (SELECT MAX(Total_Hours) FROM employee_hours);

-- Q5(e): departments with more than two employees and total salary above 1000000
SELECT d.Dept_ID, d.Dept_Name,
       COUNT(e.Emp_ID) AS Employee_Count,
       SUM(e.Salary) AS Total_Salary
FROM DEPARTMENT d
JOIN EMPLOYEE e ON e.Dept_ID = d.Dept_ID
GROUP BY d.Dept_ID, d.Dept_Name
HAVING COUNT(e.Emp_ID) > 2
   AND SUM(e.Salary) > 1000000
ORDER BY d.Dept_ID;


/* ============================================================
   QUESTION 6 — CONSTRAINTS / BANK ACCOUNT EXAMPLE
   ============================================================ */

CREATE TABLE ACCOUNT_CONSTRAINT_DEMO (
    Account_No    NUMBER(10) CONSTRAINT pk_account_demo PRIMARY KEY,
    Aadhar_No     VARCHAR2(12) CONSTRAINT uq_aadhar_demo UNIQUE,
    Customer_Name VARCHAR2(50) CONSTRAINT nn_customer_demo NOT NULL,
    Balance       NUMBER(12,2) CONSTRAINT chk_balance_demo CHECK (Balance >= 0),
    Branch        VARCHAR2(30) DEFAULT 'Chennai'
);

-- The Branch column is deliberately omitted in the first INSERT to demonstrate DEFAULT.
INSERT INTO ACCOUNT_CONSTRAINT_DEMO (Account_No, Aadhar_No, Customer_Name, Balance)
VALUES (9001, '111122223333', 'Demo Customer One', 25000);
INSERT INTO ACCOUNT_CONSTRAINT_DEMO (Account_No, Aadhar_No, Customer_Name, Balance, Branch)
VALUES (9002, '444455556666', 'Demo Customer Two', 50000, 'Mumbai');

-- Q6: display records to observe the default value and stored values
SELECT * FROM ACCOUNT_CONSTRAINT_DEMO ORDER BY Account_No;

-- Q6 viva demonstration (do NOT run these invalid INSERTs in the main script):
-- Duplicate Account_No -> PRIMARY KEY violation
-- Duplicate non-NULL Aadhar_No -> UNIQUE violation
-- Customer_Name = NULL -> NOT NULL violation
-- Balance = -1 -> CHECK violation
-- Omitted Branch -> DEFAULT 'Chennai' is used


/* ============================================================
   QUESTION 7 — ONLINE SHOPPING DATABASE
   ============================================================ */

CREATE TABLE CUSTOMER (
    Customer_ID   NUMBER(10) CONSTRAINT pk_customer PRIMARY KEY,
    Customer_Name VARCHAR2(50) NOT NULL,
    City          VARCHAR2(40)
);

CREATE TABLE PRODUCT (
    Product_ID   NUMBER(10) CONSTRAINT pk_product PRIMARY KEY,
    Product_Name VARCHAR2(60) NOT NULL,
    Category     VARCHAR2(40),
    Price        NUMBER(12,2) CONSTRAINT chk_product_price CHECK (Price >= 0)
);

CREATE TABLE ORDERS (
    Order_ID   NUMBER(10) CONSTRAINT pk_orders PRIMARY KEY,
    Customer_ID NUMBER(10) NOT NULL,
    Order_Date DATE,
    CONSTRAINT fk_orders_customer FOREIGN KEY (Customer_ID) REFERENCES CUSTOMER(Customer_ID)
);

CREATE TABLE ORDER_DETAILS (
    Order_ID   NUMBER(10),
    Product_ID NUMBER(10),
    Quantity   NUMBER(8) CONSTRAINT chk_order_quantity CHECK (Quantity > 0),
    Discount   NUMBER(5,2) CONSTRAINT chk_order_discount CHECK (Discount BETWEEN 0 AND 100),
    CONSTRAINT pk_order_details PRIMARY KEY (Order_ID, Product_ID),
    CONSTRAINT fk_orderdetails_order FOREIGN KEY (Order_ID) REFERENCES ORDERS(Order_ID),
    CONSTRAINT fk_orderdetails_product FOREIGN KEY (Product_ID) REFERENCES PRODUCT(Product_ID)
);

INSERT INTO CUSTOMER VALUES (1, 'Aman',  'Chennai');
INSERT INTO CUSTOMER VALUES (2, 'Munna', 'Delhi');
INSERT INTO CUSTOMER VALUES (3, 'Karan', 'Pune');
INSERT INTO CUSTOMER VALUES (4, 'Priya', 'Mumbai');
INSERT INTO CUSTOMER VALUES (5, 'Rohan', 'Bengaluru');

INSERT INTO PRODUCT VALUES (201, 'Laptop', 'Electronics', 80000);
INSERT INTO PRODUCT VALUES (202, 'Phone',  'Electronics', 40000);
INSERT INTO PRODUCT VALUES (203, 'Chair',  'Furniture',   12000);
INSERT INTO PRODUCT VALUES (204, 'Desk',   'Furniture',   20000);
INSERT INTO PRODUCT VALUES (205, 'Camera', 'Electronics', 60000);
INSERT INTO PRODUCT VALUES (206, 'Lamp',   'Home',         5000);
INSERT INTO PRODUCT VALUES (207, 'Sofa',   'Furniture',   50000);

INSERT INTO ORDERS VALUES (10001, 1, DATE '2025-01-15');
INSERT INTO ORDERS VALUES (10002, 2, DATE '2025-02-01');
INSERT INTO ORDERS VALUES (10003, 3, DATE '2025-02-15');
INSERT INTO ORDERS VALUES (10004, 4, DATE '2025-03-10');
INSERT INTO ORDERS VALUES (10005, 5, DATE '2025-03-20');

INSERT INTO ORDER_DETAILS VALUES (10001, 201, 1, 10);
INSERT INTO ORDER_DETAILS VALUES (10001, 202, 1,  0);
INSERT INTO ORDER_DETAILS VALUES (10002, 207, 1,  0);
INSERT INTO ORDER_DETAILS VALUES (10002, 203, 2, 10);
INSERT INTO ORDER_DETAILS VALUES (10003, 201, 1,  0);
INSERT INTO ORDER_DETAILS VALUES (10003, 205, 1,  5);
INSERT INTO ORDER_DETAILS VALUES (10004, 204, 2,  0);
INSERT INTO ORDER_DETAILS VALUES (10004, 202, 2,  5);
INSERT INTO ORDER_DETAILS VALUES (10005, 202, 1,  0);

-- Q7(a): customers whose total purchase value exceeds 100000 after discount
SELECT c.Customer_ID, c.Customer_Name,
       SUM((p.Price * od.Quantity) - (p.Price * od.Quantity * od.Discount / 100)) AS Total_Purchase
FROM CUSTOMER c
JOIN ORDERS o ON o.Customer_ID = c.Customer_ID
JOIN ORDER_DETAILS od ON od.Order_ID = o.Order_ID
JOIN PRODUCT p ON p.Product_ID = od.Product_ID
GROUP BY c.Customer_ID, c.Customer_Name
HAVING SUM((p.Price * od.Quantity) - (p.Price * od.Quantity * od.Discount / 100)) > 100000
ORDER BY Total_Purchase DESC;

-- Q7(b): most expensive product(s) in each category (ties retained)
SELECT p.Category, p.Product_Name, p.Price
FROM PRODUCT p
WHERE p.Price = (
    SELECT MAX(p2.Price)
    FROM PRODUCT p2
    WHERE p2.Category = p.Category
)
ORDER BY p.Category;

-- Q7(c): products that have never been ordered
SELECT p.Product_ID, p.Product_Name
FROM PRODUCT p
WHERE NOT EXISTS (
    SELECT 1
    FROM ORDER_DETAILS od
    WHERE od.Product_ID = p.Product_ID
);

-- Q7(d-i): customers whose names end with the letter 'n'
SELECT *
FROM CUSTOMER
WHERE Customer_Name LIKE '%n';

-- Q7(d-ii): update Munna's city to Mumbai
UPDATE CUSTOMER
SET City = 'Mumbai'
WHERE Customer_Name = 'Munna';

-- Verify the UPDATE
SELECT *
FROM CUSTOMER
WHERE Customer_Name = 'Munna';

-- Q7(e): category generating the highest total revenue after discount (ties retained)
WITH category_revenue AS (
    SELECT p.Category,
           SUM((p.Price * od.Quantity) - (p.Price * od.Quantity * od.Discount / 100)) AS Revenue
    FROM PRODUCT p
    JOIN ORDER_DETAILS od ON od.Product_ID = p.Product_ID
    GROUP BY p.Category
)
SELECT Category, Revenue
FROM category_revenue
WHERE Revenue = (SELECT MAX(Revenue) FROM category_revenue)
ORDER BY Category;

-- End of Test 1 SQL script.
