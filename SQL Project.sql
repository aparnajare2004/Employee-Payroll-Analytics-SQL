#-------------------------------PROJECT : HR & PAYROLL MANAGEMENT SYSTEM------------------------------------------------ 

CREATE DATABASE IF NOT EXISTS hr_payroll;
USE hr_payroll;
SHOW DATABASES; 

#------------------- DEPARTMENT TABLE ---------------------------

USE hr_payroll;

CREATE TABLE departments ( 
dept_id INT PRIMARY KEY,
dept_name VARCHAR(50)UNIQUE NOT NULL,
location VARCHAR(50)
);

SHOW TABLES;

INSERT INTO departments VALUES
(1, 'HR', 'Pune'),
(2, 'Development', 'Pune'),
(3, 'Finance', 'Mumbai'),
(4, 'QA', 'Pune'),
(5, 'Management', 'Mumbai');

SELECT * FROM departments; 

#------------------- EMPLOYEES TABLE --------------------------------

CREATE TABLE employees (
    emp_id INT PRIMARY KEY,
    emp_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE,
    phone VARCHAR(15),
    hire_date DATE NOT NULL,
    dept_id INT,
    job_role VARCHAR(50),
    CONSTRAINT fk_dept
        FOREIGN KEY (dept_id)
        REFERENCES departments(dept_id),
    CONSTRAINT chk_role
        CHECK (job_role IN (
            'Developer',
            'Manager',
            'HR',
            'Accountant',
            'Tester'
        ))
);

SHOW TABLES;

INSERT INTO employees VALUES
(101, 'Amit Sharma', 'amit@company.com', '9876543210', '2022-01-10', 2, 'Developer'),
(102, 'Priya Singh', 'priya@company.com', '9922334455', '2021-03-15', 1, 'HR'),
(103, 'Rahul Verma', 'rahul@company.com', '8811223344', '2020-07-22', 2, 'Manager'),
(104, 'Neha Joshi', 'neha@company.com', '9988776655', '2023-02-10', 4, 'Tester'),
(105, 'Karan Patel', 'karan@company.com', '9090909090', '2019-11-01', 3, 'Accountant'),
(106, 'Sonia Mehta', 'sonia@company.com', '8899001122', '2021-04-19', 2, 'Developer');

SELECT * FROM employees;

#--------------------- PROJECTS TABLE -------------------------

CREATE TABLE projects (
    project_id INT PRIMARY KEY,
    project_name VARCHAR(100) NOT NULL,
    start_date DATE,
    end_date DATE
); 

SHOW TABLES; 

INSERT INTO projects VALUES
(1, 'Payroll System', '2023-01-01', '2023-06-30'),
(2, 'E-Commerce Portal', '2023-02-01', '2023-09-30'),
(3, 'Mobile App', '2023-03-15', '2023-12-31'); 

SELECT * FROM projects; 

#---------------------- EMPLOYEE PROJECT TABLE ---------------------

USE hr_payroll;

CREATE TABLE employee_projects (
    emp_id INT,
    project_id INT,
    role VARCHAR(50),
    PRIMARY KEY (emp_id, project_id),
    FOREIGN KEY (emp_id)
        REFERENCES employees(emp_id),
    FOREIGN KEY (project_id)
        REFERENCES projects(project_id)
);

DESCRIBE employee_projects;

INSERT INTO employee_projects VALUES
(101, 1, 'Developer'),
(101, 2, 'Developer'),
(102, 1, 'HR Support'),
(103, 2, 'Manager'),
(106, 3, 'Developer'),
(104, 2, 'Tester'); 

SELECT * FROM employee_projects; 

#------------------------- SALARIES TABLE ----------------------------------

CREATE TABLE salaries (
    salary_id INT PRIMARY KEY,
    emp_id INT,
    basic_salary DECIMAL(10,2) NOT NULL,
    bonus DECIMAL(10,2) DEFAULT 0,
    deductions DECIMAL(10,2) DEFAULT 0,
    FOREIGN KEY (emp_id)
        REFERENCES employees(emp_id)
); 

DESCRIBE SALARIES;

INSERT INTO salaries VALUES
(1, 101, 60000, 5000, 2000),
(2, 102, 45000, 3000, 1000),
(3, 103, 80000, 7000, 5000),
(4, 104, 40000, 2000, 500),
(5, 105, 55000, 4000, 1500),
(6, 106, 62000, 6000, 2500); 

SELECT * FROM salaries;

#-------------------------- ATTENDANCE TABLE -------------------------------

CREATE TABLE attendance (
    attendance_id INT PRIMARY KEY,
    emp_id INT,
    attendance_date DATE NOT NULL,
    status VARCHAR(20) NOT NULL,
    FOREIGN KEY (emp_id)
        REFERENCES employees(emp_id)
); 

SHOW TABLES; 

INSERT INTO attendance VALUES
(1, 101, '2023-12-01', 'Present'),
(2, 102, '2023-12-01', 'Absent'),
(3, 103, '2023-12-01', 'Present'),
(4, 104, '2023-12-01', 'Leave'),
(5, 105, '2023-12-01', 'Present'),
(6, 106, '2023-12-01', 'Present'); 

SELECT * FROM attendance;

#-------------------------------------------------- ACTUAL SQL QUERIES --------------------------------------------------

#------------------------------------------------- (BASIC QUERIES) ------------------------------------------------------

# 1.List All Employees 

SELECT * FROM employees; 

# 2. Employees hired after 2021 

SELECT * FROM employees 
WHERE hire_date >= '2022-01-01'; 

# 3. HR department employees 

SELECT e.*
FROM employees e
JOIN departments d
ON e.dept_id = d.dept_id
WHERE d.dept_name = 'HR'; 

#------------------------------------------------- (FILTERING & SORTING) --------------------------------------------------

# 1. Employees with salary > 50000 

SELECT e.emp_id, e.emp_name, s.basic_salary
FROM employees e
JOIN salaries s
ON e.emp_id = s.emp_id
WHERE s.basic_salary > 50000; 

# 2. Order employees by hire_date 

SELECT * FROM employees
ORDER BY hire_date ASC; 

# 3. Employees not in Development department 

SELECT e.*
FROM employees e
JOIN departments d 
ON e.dept_id = d.dept_id 
WHERE d.dept_name <> 'Development';

#--------------------------------------------(AGGREGATE FUNCTIONS)---------------------------------------------

# 1. Count employees in each department 

SELECT d.dept_name, COUNT(e.emp_id) AS total_employees
FROM departments d
LEFT JOIN employees e
ON d.dept_id = e.dept_id
GROUP BY d.dept_name;

# 2. Average salary of developers 

SELECT AVG(s.basic_salary) AS avg_developer_salary
FROM employees e
JOIN salaries s ON e.emp_id = s.emp_id
WHERE e.job_role = 'Developer';

# 3. Maximum salary in company 

SELECT MAX(basic_salary)AS maximum_salary
FROM salaries; 

#---------------------------------------------(GROUP BY & HAVING CLAUSE)-------------------------------------------------------

# 1. Average salary per departmentt

SELECT d.dept_name,
       AVG(s.basic_salary) AS avg_salary
FROM departments d
JOIN employees e ON d.dept_id = e.dept_id
JOIN salaries s ON e.emp_id = s.emp_id
GROUP BY d.dept_name;
 
# 2. Departments with more than 2 employees 

SELECT d.dept_name,
       COUNT(e.emp_id) AS total_employees
FROM departments d
JOIN employees e ON d.dept_id = e.dept_id
GROUP BY d.dept_name
HAVING COUNT(e.emp_id) > 2; 

#----------------------------------------------------(JOINS-ALL TYPES)----------------------------------------------------------

# 1. Employees with departments 

SELECT e.emp_name, d.dept_name
FROM employees e
INNER JOIN departments d
ON e.dept_id = d.dept_id;

# 2. Employees with saary details 

SELECT e.emp_name, s.basic_salary,
       s.bonus, s.deductions
FROM employees e
INNER JOIN salaries s
ON e.emp_id = s.emp_id; 

# 3. Projects with assigned employees 

SELECT p.project_name, e.emp_name, ep.role
FROM projects p
INNER JOIN employee_projects ep
ON p.project_id = ep.project_id
INNER JOIN employees e
ON ep.emp_id = e.emp_id; 

# 4. Departments with no employees(right join)

SELECT d.dept_id, d.dept_name
FROM employees e
RIGHT JOIN departments d
ON e.dept_id = d.dept_id
WHERE e.emp_id IS NULL;

# 5. Full join alternative using UNION 

SELECT e.emp_name, d.dept_name
FROM employees e
LEFT JOIN departments d
ON e.dept_id = d.dept_id

UNION

SELECT e.emp_name, d.dept_name
FROM employees e
RIGHT JOIN departments d
ON e.dept_id = d.dept_id;

#----------------------------------------------(subqueries/nested queries)--------------------------------------------------

# 1. Employees earning more than company average

SELECT e.emp_name, s.basic_salary
FROM employees e
JOIN salaries s ON e.emp_id = s.emp_id
WHERE s.basic_salary >
      (SELECT AVG(basic_salary) FROM salaries);

# 2. Highest earning employee

SELECT e.emp_name, s.basic_salary
FROM employees e
JOIN salaries s ON e.emp_id = s.emp_id
WHERE s.basic_salary =
      (SELECT MAX(basic_salary) FROM salaries);

# 3. Employees not assigned to any project

SELECT *
FROM employees
WHERE emp_id NOT IN (
    SELECT emp_id FROM employee_projects
);

#--------------------------------------------------------(NESTED QUERIES)---------------------------------------------

# 1. Second highest salary
SELECT MAX(basic_salary) AS second_highest_salary
FROM salaries
WHERE basic_salary < (
    SELECT MAX(basic_salary)
    FROM salaries
);

# 2. Projects with more than 2 employees
SELECT p.project_name
FROM projects p
JOIN employee_projects ep
ON p.project_id = ep.project_id
GROUP BY p.project_id, p.project_name
HAVING COUNT(ep.emp_id) > 2;

# 3. Departments having average salary (greater than Finance department)
SELECT d.dept_name,
       AVG(s.basic_salary) AS avg_salary
FROM departments d
JOIN employees e ON d.dept_id = e.dept_id
JOIN salaries s ON e.emp_id = s.emp_id
GROUP BY d.dept_id, d.dept_name
HAVING AVG(s.basic_salary) > (
    SELECT AVG(s2.basic_salary)
    FROM employees e2
    JOIN salaries s2 ON e2.emp_id = s2.emp_id
    JOIN departments d2 ON e2.dept_id = d2.dept_id
    WHERE d2.dept_name = 'Finance'
); 

#----------------------------------------------------(ADVANCED QUERIES)-------------------------------------------------

# 1. Total payroll cost per employee
SELECT e.emp_name,
       (s.basic_salary + s.bonus - s.deductions)
       AS total_payroll
FROM employees e
JOIN salaries s ON e.emp_id = s.emp_id;

# 2. Rank employees by salary (Window Function)
SELECT e.emp_name,
       s.basic_salary,
       DENSE_RANK() OVER (
           ORDER BY s.basic_salary DESC
       ) AS salary_rank
FROM employees e
JOIN salaries s ON e.emp_id = s.emp_id;

# 3. Month-wise attendance summary
SELECT DATE_FORMAT(attendance_date, '%Y-%m') AS month,
       status,
       COUNT(*) AS total_records
FROM attendance
GROUP BY DATE_FORMAT(attendance_date, '%Y-%m'),
         status
ORDER BY month, status; 

#-----------------------------------------------------(VIEWS)-------------------------------------------------------------

# 1. High Earners View

CREATE VIEW high_earners AS
SELECT emp_id, basic_salary
FROM salaries
WHERE basic_salary > 60000;

SELECT * FROM high_earners;

# 2. Department-wise Salary Summary

CREATE VIEW dept_salary_summary AS
SELECT d.dept_name,
       AVG(s.basic_salary) AS avg_salary
FROM employees e
JOIN salaries s ON e.emp_id = s.emp_id
JOIN departments d ON d.dept_id = e.dept_id
GROUP BY d.dept_name;

SELECT * FROM dept_salary_summary;


# 3. Employee Project Allocation

CREATE VIEW employee_project_view AS
SELECT e.emp_name,
       p.project_name,
       ep.role
FROM employees e
JOIN employee_projects ep
ON e.emp_id = ep.emp_id
JOIN projects p
ON p.project_id = ep.project_id;

SELECT * FROM employee_project_view;

#--------------------------------------------------------(DML OPERATIONS)------------------------------------------------------
# 1. Update salary

UPDATE salaries
SET basic_salary = 65000
WHERE emp_id = 101;

SELECT * FROM salaries
WHERE emp_id = 101;

# 2. Delete all Absent attendance

DELETE FROM attendance
WHERE attendance_id=2;

SELECT * FROM attendance;

# 3. Insert a new project

INSERT INTO projects
(project_id, project_name, start_date, end_date)
VALUES
(4, 'HR Automation', '2024-01-01', '2024-06-30');

SELECT * FROM projects;

# 4. Transfer an employee to another department

UPDATE employees
SET dept_id = 3
WHERE emp_id = 101;

SELECT * FROM employees
WHERE emp_id = 101; 

#-------------------------------------------------------(CONSTRAINTS & INDEX)-----------------------------------------------

# 1. Create index on email

CREATE INDEX idx_employee_email
ON employees(email);

SHOW INDEX FROM employees; 

#-------------------------------------------------------(CHECK CONSTRAINTS)-----------------------------------------------------

# 1. Add CHECK constraint for age >= 18

ALTER TABLE employees
ADD COLUMN age INT;

UPDATE employees
SET age = 25
WHERE emp_id > 0;

ALTER TABLE employees
ADD CONSTRAINT chk_employee_age
CHECK (age >= 18);

SHOW CREATE TABLE employees;

# 2. Add NOT NULL to phone column

ALTER TABLE employees
MODIFY phone VARCHAR(15) NOT NULL;

DESCRIBE employees;

#--------------------------------------------------(CASE STUDY QUERIES)-------------------------------------------------------

# 1. Total payroll cost of company 

SELECT 
SUM(basic_salary + bonus - deductions)
AS total_payroll_cost
FROM salaries; 

# 2. Employee working on maximum projects

SELECT
e.emp_name,
COUNT(ep.project_id) AS total_projects
FROM employees e
JOIN employee_projects ep
ON e.emp_id = ep.emp_id
GROUP BY e.emp_id, e.emp_name
HAVING COUNT(ep.project_id) = (
    SELECT MAX(project_count)
    FROM (
        SELECT COUNT(*) AS project_count
        FROM employee_projects
        GROUP BY emp_id
    ) AS project_counts
);

# 3. Department with Highest Employee Count 

SELECT
d.dept_name,
COUNT(e.emp_id) AS total_employees
FROM departments d
LEFT JOIN employees e
ON d.dept_id = e.dept_id
GROUP BY d.dept_id, d.dept_name
ORDER BY total_employees DESC
LIMIT 1; 

# 4. Least Busy Project

SELECT
p.project_name,
COUNT(ep.emp_id) AS total_employees
FROM projects p
LEFT JOIN employee_projects ep
ON p.project_id = ep.project_id
GROUP BY p.project_id, p.project_name
ORDER BY total_employees ASC
LIMIT 1;

# 5. Employees with 100% attendance 

SELECT
e.emp_name,
COUNT(*) AS total_days,
SUM(
    CASE
        WHEN a.status = 'Present' THEN 1
        ELSE 0
    END
) AS present_days
FROM employees e
JOIN attendance a
ON e.emp_id = a.emp_id
GROUP BY e.emp_id, e.emp_name
HAVING COUNT(*) =
SUM(
    CASE
        WHEN a.status = 'Present' THEN 1
        ELSE 0
    END
);

#---------------------------------------------------FINAL PROJECT VERIFICATION----------------------------------------------------------------------------------

# Check all tables
SHOW TABLES;

# Check all views
SHOW FULL TABLES
WHERE Table_type = 'VIEW';

# Check employee records
SELECT * FROM employees;

# Check salary records
SELECT * FROM salaries;

# Check attendance records
SELECT * FROM attendance;

# Check employee project allocation
SELECT * FROM employee_project_view;

# Check indexes
SHOW INDEX FROM employees;

# Check employee table constraints
SHOW CREATE TABLE employees;
