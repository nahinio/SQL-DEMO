-- =============================================================
--  everything.sql  |  SQL Master Practice File
--  Covers: DDL, DML, Safe Mode, SELECT, GROUP BY,
--          HAVING, Subqueries, JOINs
--  Run in MySQL Workbench or any MySQL-compatible client.
-- =============================================================


-- =============================================================
--  SECTION 0: Setup — create & use a fresh demo database
-- =============================================================

DROP DATABASE IF EXISTS sql_demo;
CREATE DATABASE IF NOT EXISTS sql_demo;
USE sql_demo;


-- =============================================================
--  SECTION 1: DDL — Create Tables
-- =============================================================

-- Department table (parent)
CREATE TABLE department (
    dnumber     INT          PRIMARY KEY,
    dname       VARCHAR(50)  NOT NULL,
    dlocation   VARCHAR(50),
    budget      DECIMAL(12, 2)
);

-- Employee table (child of department)
CREATE TABLE employee (
    ssn             INT           PRIMARY KEY,
    name            VARCHAR(60)   NOT NULL,
    gender          CHAR(1),
    salary          DECIMAL(10, 2),
    employment_type VARCHAR(20)   DEFAULT 'Full-Time',
    department_id   INT,
    supervisor_ssn  INT,
    bonus           DECIMAL(10, 2) DEFAULT 0,
    CONSTRAINT fk_dept
        FOREIGN KEY (department_id) REFERENCES department(dnumber)
        ON DELETE SET NULL,
    CONSTRAINT fk_supervisor
        FOREIGN KEY (supervisor_ssn) REFERENCES employee(ssn)
        ON DELETE SET NULL
);

-- Project table (child of department)
CREATE TABLE project (
    pnumber         INT          PRIMARY KEY,
    pname           VARCHAR(60)  NOT NULL,
    department_id   INT,
    manager_ssn     INT,
    CONSTRAINT fk_proj_dept
        FOREIGN KEY (department_id) REFERENCES department(dnumber)
        ON DELETE SET NULL,
    CONSTRAINT fk_proj_mgr
        FOREIGN KEY (manager_ssn) REFERENCES employee(ssn)
        ON DELETE SET NULL
);


-- =============================================================
--  SECTION 2: DDL — Alter Tables
-- =============================================================

-- Add a column
ALTER TABLE employee ADD COLUMN hire_date DATE AFTER name;

-- Modify a column
ALTER TABLE employee MODIFY COLUMN name VARCHAR(80);

-- Rename a column
ALTER TABLE employee CHANGE COLUMN hire_date joined_on DATE;

-- Add a default
ALTER TABLE department ALTER budget SET DEFAULT 0;

-- Drop a column (uncomment to run)
-- ALTER TABLE employee DROP COLUMN joined_on;


-- =============================================================
--  SECTION 3: DML — Insert Seed Data
-- =============================================================

INSERT INTO department VALUES
    (1, 'Engineering',  'Houston',    500000.00),
    (2, 'Marketing',    'New York',   200000.00),
    (3, 'HR',           'Chicago',    150000.00),
    (4, 'Finance',      'Houston',    300000.00),
    (5, 'Research',     'Austin',     400000.00);

-- Insert employees (no supervisor yet for top-level)
INSERT INTO employee (ssn, name, gender, salary, employment_type, department_id, supervisor_ssn) VALUES
    (101, 'Alice Johnson',  'F', 95000,  'Full-Time',  1, NULL),
    (102, 'Bob Smith',      'M', 72000,  'Full-Time',  1, 101),
    (103, 'Carol White',    'F', 61000,  'Full-Time',  1, 101),
    (104, 'David Brown',    'M', 55000,  'Part-Time',  2, NULL),
    (105, 'Eva Martinez',   'F', 48000,  'Full-Time',  2, 104),
    (106, 'Frank Lee',      'M', 43000,  'Part-Time',  3, NULL),
    (107, 'Grace Kim',      'F', 80000,  'Full-Time',  4, NULL),
    (108, 'Hank Wilson',    'M', 90000,  'Full-Time',  5, NULL),
    (109, 'Ivy Chen',       'F', 67000,  'Full-Time',  5, 108),
    (110, 'Jack Davis',     'M', 52000,  'Part-Time',  NULL, NULL); -- no dept

INSERT INTO project VALUES
    (1, 'Alpha Launch',    1, 101),
    (2, 'Beta Campaign',   2, 104),
    (3, 'Gamma Research',  5, 108),
    (4, 'Delta Finance',   4, 107),
    (5, 'Epsilon HR',      3, 106);


-- =============================================================
--  SECTION 4: DML — Update & Delete
-- =============================================================

-- Standard update (safe — uses primary key)
UPDATE employee SET salary = 96000 WHERE ssn = 101;

-- Update multiple columns
UPDATE employee SET salary = 75000, bonus = 5000 WHERE ssn = 102;

-- Delete a specific row (safe — uses primary key)
-- DELETE FROM employee WHERE ssn = 110;   -- uncomment to run


-- =============================================================
--  SECTION 5: SAFE MODE  (SQL_SAFE_UPDATES)
-- =============================================================

-- Check current safe mode setting
SELECT @@SQL_SAFE_UPDATES;   -- 1 = ON, 0 = OFF

-- ❌ The following would be BLOCKED in safe mode:
--    UPDATE employee SET bonus = 1000;          -- no WHERE with key
--    DELETE FROM employee;                      -- no WHERE at all
--    UPDATE employee SET bonus = 0 WHERE name = 'Bob Smith';  -- non-key WHERE

-- ✅ ALLOWED in safe mode (WHERE on primary key)
UPDATE employee SET bonus = 2000 WHERE ssn = 103;
DELETE FROM employee WHERE ssn = 110 LIMIT 1;   -- LIMIT also satisfies safe mode

-- Pattern: disable → run intentional full-table op → re-enable
SET SQL_SAFE_UPDATES = 0;

UPDATE employee SET bonus = 0;   -- intentional full-table reset

SET SQL_SAFE_UPDATES = 1;        -- ← ALWAYS re-enable!


-- =============================================================
--  SECTION 6: SELECT & Filtering
-- =============================================================

-- All rows
SELECT * FROM employee;

-- Specific columns
SELECT name, salary FROM employee;

-- Distinct values
SELECT DISTINCT gender FROM employee;

-- Computed column with alias
SELECT name, salary / 12 AS monthly_salary FROM employee;

-- WHERE conditions
SELECT * FROM employee WHERE salary >= 70000;
SELECT * FROM employee WHERE gender = 'F' AND salary > 60000;

-- Range
SELECT * FROM employee WHERE salary BETWEEN 50000 AND 80000;

-- Set membership
SELECT * FROM employee WHERE department_id IN (1, 5);
SELECT * FROM employee WHERE department_id NOT IN (1, 5);

-- NULL check
SELECT * FROM employee WHERE department_id IS NULL;
SELECT * FROM employee WHERE supervisor_ssn IS NOT NULL;

-- Pattern matching
SELECT * FROM employee WHERE name LIKE 'A%';    -- starts with A
SELECT * FROM employee WHERE name LIKE '%son';  -- ends with son
SELECT * FROM employee WHERE name LIKE '%e%';   -- contains e

-- ORDER BY
SELECT name, salary FROM employee ORDER BY salary DESC;
SELECT name, salary FROM employee ORDER BY department_id ASC, salary DESC;

-- LIMIT / OFFSET
SELECT name, salary FROM employee ORDER BY salary DESC LIMIT 3;       -- top 3
SELECT name, salary FROM employee ORDER BY salary DESC LIMIT 2, 3;   -- skip 2, next 3

-- Aggregate functions
SELECT MIN(salary) AS min_sal,
       MAX(salary) AS max_sal,
       AVG(salary) AS avg_sal,
       SUM(salary) AS total_sal,
       COUNT(*)    AS headcount
FROM employee;


-- =============================================================
--  SECTION 7: GROUP BY
-- =============================================================

-- Total employees per department
SELECT   department_id, COUNT(*) AS total_employees
FROM     employee
GROUP BY department_id;

-- Average salary by gender
SELECT   gender, AVG(salary) AS avg_salary
FROM     employee
GROUP BY gender;

-- Total salary per department, sorted highest first
SELECT   department_id, SUM(salary) AS total_salary
FROM     employee
GROUP BY department_id
ORDER BY total_salary DESC;

-- Multi-column GROUP BY: count per dept per gender
SELECT   department_id, gender, COUNT(*) AS headcount
FROM     employee
GROUP BY department_id, gender;

-- COUNT non-NULL supervisor (employees who have a supervisor)
SELECT   department_id, COUNT(supervisor_ssn) AS has_supervisor_count
FROM     employee
GROUP BY department_id;

-- COUNT(*) vs COUNT(col): COUNT(*) includes NULLs, COUNT(col) does not
SELECT   COUNT(*)              AS total_rows,
         COUNT(department_id)  AS rows_with_dept
FROM     employee;


-- =============================================================
--  SECTION 8: HAVING
-- =============================================================

-- Departments with MORE than 2 employees
SELECT   department_id, COUNT(*) AS total
FROM     employee
GROUP BY department_id
HAVING   COUNT(*) > 2;

-- Departments where average salary exceeds 60 000
SELECT   department_id, AVG(salary) AS avg_sal
FROM     employee
GROUP BY department_id
HAVING   AVG(salary) > 60000;

-- WHERE + HAVING together:
-- Among Full-Time employees, show depts where max salary > 70k
SELECT   department_id, MAX(salary) AS max_sal
FROM     employee
WHERE    employment_type = 'Full-Time'
GROUP BY department_id
HAVING   MAX(salary) > 70000;

-- Departments with total payroll between 100k and 200k
SELECT   department_id, SUM(salary) AS payroll
FROM     employee
GROUP BY department_id
HAVING   SUM(salary) BETWEEN 100000 AND 200000;

-- Using SELECT alias in HAVING (MySQL extension)
SELECT   department_id, COUNT(*) AS headcount
FROM     employee
GROUP BY department_id
HAVING   headcount >= 2;


-- =============================================================
--  SECTION 9: SUBQUERIES
-- =============================================================

-- 9a. Scalar subquery — employees above overall average salary
SELECT name, salary
FROM   employee
WHERE  salary > (SELECT AVG(salary) FROM employee);

-- 9b. Scalar subquery — employee with highest salary
SELECT name, salary
FROM   employee
WHERE  salary = (SELECT MAX(salary) FROM employee);

-- 9c. IN subquery — employees in departments located in Houston
SELECT name
FROM   employee
WHERE  department_id IN (
    SELECT dnumber
    FROM   department
    WHERE  dlocation = 'Houston'
);

-- 9d. NOT IN subquery — employees who manage no project
SELECT name
FROM   employee
WHERE  ssn NOT IN (
    SELECT manager_ssn
    FROM   project
    WHERE  manager_ssn IS NOT NULL
);

-- 9e. Correlated subquery — employees earning above their own dept average
SELECT name, salary, department_id
FROM   employee e1
WHERE  salary > (
    SELECT AVG(salary)
    FROM   employee e2
    WHERE  e2.department_id = e1.department_id
);

-- 9f. EXISTS — departments that have at least one employee
SELECT dname
FROM   department d
WHERE  EXISTS (
    SELECT 1
    FROM   employee e
    WHERE  e.department_id = d.dnumber
);

-- 9g. NOT EXISTS — departments with NO employees
SELECT dname
FROM   department d
WHERE  NOT EXISTS (
    SELECT 1
    FROM   employee e
    WHERE  e.department_id = d.dnumber
);

-- 9h. Derived table — average of dept averages
SELECT AVG(dept_avg) AS overall_avg
FROM (
    SELECT department_id, AVG(salary) AS dept_avg
    FROM   employee
    WHERE  department_id IS NOT NULL
    GROUP BY department_id
) AS dept_summary;

-- 9i. Subquery in SELECT column — show company-wide max next to each row
SELECT name,
       salary,
       (SELECT MAX(salary) FROM employee) AS company_max,
       salary - (SELECT AVG(salary) FROM employee) AS diff_from_avg
FROM   employee;

-- 9j. ALL — employees earning more than every employee in dept 3
SELECT name, salary
FROM   employee
WHERE  salary > ALL (
    SELECT salary FROM employee WHERE department_id = 3
);

-- 9k. ANY — employees earning more than at least one employee in dept 3
SELECT name, salary
FROM   employee
WHERE  salary > ANY (
    SELECT salary FROM employee WHERE department_id = 3
);

-- 9l. CTE (Common Table Expression) — readable alternative to derived table
WITH dept_avg AS (
    SELECT department_id, AVG(salary) AS avg_sal
    FROM   employee
    WHERE  department_id IS NOT NULL
    GROUP BY department_id
)
SELECT e.name, e.salary, d.avg_sal,
       ROUND(e.salary - d.avg_sal, 2) AS above_avg_by
FROM   employee e
JOIN   dept_avg d ON e.department_id = d.department_id
WHERE  e.salary > d.avg_sal
ORDER BY above_avg_by DESC;


-- =============================================================
--  SECTION 10: JOINs
-- =============================================================

-- 10a. INNER JOIN — employees with their department name
SELECT e.name, d.dname, e.salary
FROM   employee e
INNER JOIN department d ON e.department_id = d.dnumber;

-- 10b. INNER JOIN — three tables: employee, department, project
SELECT e.name, d.dname, p.pname
FROM   employee  e
INNER JOIN department d ON e.department_id  = d.dnumber
INNER JOIN project    p ON p.department_id  = d.dnumber;

-- 10c. LEFT JOIN — all employees, even those without a department
SELECT e.name, d.dname
FROM   employee e
LEFT JOIN department d ON e.department_id = d.dnumber;

-- 10d. LEFT JOIN anti-pattern — employees with NO department
SELECT e.name
FROM   employee e
LEFT JOIN department d ON e.department_id = d.dnumber
WHERE  d.dnumber IS NULL;

-- 10e. RIGHT JOIN — all departments, including empty ones
SELECT e.name, d.dname
FROM   employee e
RIGHT JOIN department d ON e.department_id = d.dnumber;

-- 10f. RIGHT JOIN anti-pattern — departments with NO employees
SELECT d.dname
FROM   employee e
RIGHT JOIN department d ON e.department_id = d.dnumber
WHERE  e.ssn IS NULL;

-- 10g. FULL OUTER JOIN simulation (MySQL workaround with UNION)
SELECT e.name, d.dname
FROM   employee e
LEFT  JOIN department d ON e.department_id = d.dnumber
UNION
SELECT e.name, d.dname
FROM   employee e
RIGHT JOIN department d ON e.department_id = d.dnumber;

-- 10h. SELF JOIN — employee alongside their supervisor's name
SELECT e.name       AS employee,
       s.name       AS supervisor
FROM   employee e
LEFT JOIN employee s ON e.supervisor_ssn = s.ssn
ORDER BY supervisor;

-- 10i. CROSS JOIN — every employee paired with every department
SELECT e.name, d.dname
FROM   employee e
CROSS JOIN department d
ORDER BY e.name, d.dname;

-- 10j. JOIN + GROUP BY + HAVING — dept name, headcount >= 2
SELECT   d.dname,
         COUNT(e.ssn) AS headcount,
         AVG(e.salary) AS avg_salary
FROM     department d
LEFT JOIN employee e ON e.department_id = d.dnumber
GROUP BY d.dname
HAVING   COUNT(e.ssn) >= 2
ORDER BY headcount DESC;

-- 10k. JOIN + Subquery — employees above their department average
SELECT e.name, e.salary, a.avg_sal,
       ROUND(e.salary - a.avg_sal, 2) AS surplus
FROM   employee e
JOIN (
    SELECT department_id, AVG(salary) AS avg_sal
    FROM   employee
    WHERE  department_id IS NOT NULL
    GROUP BY department_id
) a ON e.department_id = a.department_id
WHERE e.salary > a.avg_sal
ORDER BY surplus DESC;


-- =============================================================
--  SECTION 11: Execution Order Reference Query
--  Shows all major clauses in their correct order
-- =============================================================

SELECT   d.dname,
         COUNT(e.ssn)      AS headcount,
         AVG(e.salary)     AS avg_sal,
         MAX(e.salary)     AS max_sal
FROM     department d                              -- 1. FROM
LEFT JOIN employee  e ON e.department_id = d.dnumber  -- 1. JOIN
WHERE    e.employment_type = 'Full-Time'           -- 2. WHERE (row filter)
GROUP BY d.dname                                   -- 3. GROUP BY
HAVING   COUNT(e.ssn) >= 1                         -- 4. HAVING (group filter)
ORDER BY avg_sal DESC                              -- 7. ORDER BY
LIMIT    5;                                        -- 8. LIMIT


-- =============================================================
--  SECTION 12: CASE Expression
-- =============================================================

-- ---- Simple CASE: map gender code to full label ----
SELECT name,
       CASE gender
           WHEN 'M' THEN 'Male'
           WHEN 'F' THEN 'Female'
           ELSE 'Other'
       END AS gender_label
FROM employee;

-- ---- Searched CASE: salary band labelling ----
SELECT name, salary,
       CASE
           WHEN salary >= 90000 THEN 'Senior'
           WHEN salary >= 60000 THEN 'Mid'
           WHEN salary >= 40000 THEN 'Junior'
           ELSE 'Intern'
       END AS salary_band
FROM employee
ORDER BY salary DESC;

-- ---- CASE in ORDER BY: custom sort priority ----
SELECT e.name, d.dname
FROM   employee e
JOIN   department d ON e.department_id = d.dnumber
ORDER BY
    CASE d.dname
        WHEN 'Engineering' THEN 1
        WHEN 'Research'    THEN 2
        ELSE 3
    END,
    e.name ASC;

-- ---- CASE in GROUP BY: bucket employees into salary bands ----
SELECT
    CASE
        WHEN salary >= 90000 THEN 'Senior'
        WHEN salary >= 60000 THEN 'Mid'
        WHEN salary >= 40000 THEN 'Junior'
        ELSE 'Intern'
    END AS salary_band,
    COUNT(*) AS headcount,
    AVG(salary) AS avg_salary
FROM employee
GROUP BY salary_band
ORDER BY avg_salary DESC;

-- ---- CASE inside Aggregate Functions: pivot-style counts ----
SELECT
    COUNT(CASE WHEN gender = 'M' THEN 1 END)          AS male_count,
    COUNT(CASE WHEN gender = 'F' THEN 1 END)          AS female_count,
    SUM(CASE WHEN gender = 'M' THEN salary ELSE 0 END) AS male_payroll,
    SUM(CASE WHEN gender = 'F' THEN salary ELSE 0 END) AS female_payroll
FROM employee;

-- ---- CASE with NULL check ----
SELECT name,
       CASE
           WHEN department_id IS NULL THEN 'Unassigned'
           ELSE 'Assigned'
       END AS dept_status,
       CASE
           WHEN supervisor_ssn IS NULL THEN 'No Supervisor'
           ELSE 'Has Supervisor'
       END AS supervisor_status
FROM employee;

-- ---- CASE in HAVING: label + filter groups ----
SELECT   department_id,
         COUNT(*)  AS headcount,
         CASE WHEN COUNT(*) > 2 THEN 'Large' ELSE 'Small' END AS size_label
FROM     employee
GROUP BY department_id
HAVING   COUNT(*) > 1
ORDER BY headcount DESC;

-- ---- CASE + JOIN: employee with dept name and employment label ----
SELECT e.name,
       d.dname,
       CASE e.employment_type
           WHEN 'Full-Time' THEN 'FT'
           WHEN 'Part-Time' THEN 'PT'
           ELSE 'Unknown'
       END AS emp_type_short,
       CASE
           WHEN e.salary >= 80000 THEN '🟢 High'
           WHEN e.salary >= 55000 THEN '🟡 Medium'
           ELSE '🔴 Low'
       END AS salary_tier
FROM   employee e
LEFT JOIN department d ON e.department_id = d.dnumber
ORDER BY e.salary DESC;


-- =============================================================
--  END OF everything.sql
-- =============================================================
