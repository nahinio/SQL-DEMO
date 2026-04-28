<<<<<<< HEAD
# 🗄️ SQL Master Cheatsheet

A comprehensive, visually clean reference for **DDL**, **DML**, **Data Retrieval**, **GROUP BY / HAVING**, **Subqueries**, and **JOINs** in MySQL.

> 📄 All runnable examples are collected in [`everything.sql`](./everything.sql) — open it to practice every query shown here.

=======
# SQL Cheatsheet
>>>>>>> f4662b0d7a9f663f7988cc561d2a1f19f1b8861f
---

## I. Data Definition Language (DDL)

### 1. Database Operations
```sql
-- Create Database
CREATE DATABASE IF NOT EXISTS database_name;

-- Drop Database
DROP DATABASE database_name;
```

### 2. Table Creation & Constraints
**Schema Reading Conventions:**
- **_Bold Underlined_**: Primary Key
- **Bold Italic**: Foreign Key

**Basic Table Creation:**
```sql
CREATE TABLE table_name (
    attribute1 datatype(size),
    attribute2 datatype(size),
    constraint_name constraint_type
);
```
**Common Datatypes:**
- `INT` : Whole numbers (e.g., 172)
- `DECIMAL(totalDigits, digitsAfterDecimal)` : Exact fractional numbers (e.g., 3.79)
- `FLOAT(totalDigits, digitsAfterDecimal)` : Floating-point numbers
- `VARCHAR(maxCharacters)` : Strings / text
- `DATE` : YYYY-MM-DD
- `DATETIME` : CCYY-MM-DD hh:mm:ss

**Primary Keys:**
```sql
-- Single PK
CREATE TABLE student (
    id INT PRIMARY KEY
);

-- Composite PK
CREATE TABLE dependent (
    essn INT,
    dependent_name VARCHAR(15),
    PRIMARY KEY (essn, dependent_name)
);
```

**Foreign Keys & Referential Integrity:**
```sql
-- Standard FK
CONSTRAINT fk_course FOREIGN KEY (course_taken) REFERENCES course(course_code);

-- ON DELETE CASCADE
FOREIGN KEY (essn) REFERENCES employee(ssn) ON DELETE CASCADE;

-- ON DELETE SET NULL
FOREIGN KEY (dno) REFERENCES department(dnumber) ON DELETE SET NULL;
```

### 3. Table Alterations
```sql
-- Add columns
ALTER TABLE table_name ADD COLUMN column_name datatype AFTER existing_column;
ALTER TABLE table_name ADD COLUMN (col1 datatype, col2 datatype);

-- Modify column
ALTER TABLE table_name MODIFY COLUMN column_name new_datatype;
ALTER TABLE table_name CHANGE COLUMN old_name new_name datatype;

-- Drop column
ALTER TABLE table_name DROP COLUMN column_name;

-- Rename table
ALTER TABLE old_tablename RENAME new_tablename;

-- Add AUTO_INCREMENT
ALTER TABLE table_name MODIFY id INT AUTO_INCREMENT;

-- Set / Drop Defaults
ALTER TABLE table_name ALTER column_name SET DEFAULT value;
ALTER TABLE table_name ALTER column_name DROP DEFAULT;
```
**Alteration Warnings:**
- `VARCHAR` → `INT` : Text lost
- `FLOAT` → `INT` : Decimal truncated
- `VARCHAR(100)` → `VARCHAR(5)` : Text cut off
- `DATETIME` → `VARCHAR` : Becomes string

**7 Rules for Changing Datatypes:**
1. Data compatibility
2. Size matters
3. Numeric range
4. Constraint compatibility
5. Nullability
6. Indexes
7. Application impact

### 4. Dropping Tables
```sql
DROP TABLE table_name;
-- Must drop Child tables before Parent tables if foreign keys exist.
```

---

## II. Data Manipulation Language (DML)

### 1. Data Insertion
```sql
-- Specific columns
INSERT INTO table_name (col1, col2) VALUES (value1, value2);

-- All columns (order must match)
INSERT INTO table_name VALUES (value1, value2, value3);
```

### 2. Data Update
```sql
UPDATE table_name
SET column_name = new_value
WHERE condition;
-- Warning: Omitting WHERE updates all rows!
```

### 3. Data Deletion
```sql
DELETE FROM table_name WHERE condition;
-- Warning: Omitting WHERE deletes all rows!
-- Referential integrity: cannot delete parent with existing child records unless ON DELETE CASCADE is used.
```

---

## III. Safe Mode — SQL_SAFE_UPDATES

MySQL's **safe mode** (`SQL_SAFE_UPDATES = 1`) prevents accidental mass `UPDATE` or `DELETE` statements that lack a `WHERE` clause referencing a **key column**. It is **ON by default** in MySQL Workbench.

### Check & Toggle Safe Mode
```sql
-- Check current state (1 = ON, 0 = OFF)
SELECT @@SQL_SAFE_UPDATES;

-- Disable safe mode for the current session
SET SQL_SAFE_UPDATES = 0;

-- Re-enable safe mode
SET SQL_SAFE_UPDATES = 1;
```

### What Safe Mode Blocks
```sql
-- ❌ BLOCKED: UPDATE with no WHERE key column
UPDATE employee SET salary = 50000;

-- ❌ BLOCKED: DELETE with no WHERE at all
DELETE FROM employee;

-- ❌ BLOCKED: WHERE on a non-key column
UPDATE employee SET salary = 50000 WHERE name = 'Alice';
```

### What Safe Mode Allows
```sql
-- ✅ ALLOWED: WHERE references primary key
UPDATE employee SET salary = 50000 WHERE ssn = 123456789;

-- ✅ ALLOWED: DELETE with primary key in WHERE
DELETE FROM employee WHERE ssn = 123456789;

-- ✅ ALLOWED: WHERE uses LIMIT
DELETE FROM employee WHERE salary < 0 LIMIT 1;
```

### Safe Pattern — Disable, Run, Re-enable
```sql
-- Best practice when you intentionally need a full-table update
SET SQL_SAFE_UPDATES = 0;

UPDATE employee SET bonus = 0;  -- intentional full-table update

SET SQL_SAFE_UPDATES = 1;       -- always re-enable after!
```

> ⚠️ **Warning:** Always re-enable safe mode after disabling it. Leaving it off means one missing `WHERE` clause can wipe your entire table.

---

## IV. Data Retrieval (SELECT & Filtering)

### 1. Basic Retrieval
```sql
SELECT * FROM table_name;
SELECT col1, col2 FROM table_name;
SELECT DISTINCT column_name FROM table_name;
SELECT (salary / 5) AS divided_salary FROM employee;
```

### 2. Conditions & Operators
```sql
-- Strings must use single quotes
WHERE name = 'John Smith';

-- Comparison: <, >, <=, >=, =, !=, <>
-- Logical: AND, OR, NOT
-- Compound
WHERE salary >= 30000 AND gender = 'M';

-- Range
WHERE salary BETWEEN 40000 AND 50000;
WHERE salary NOT BETWEEN 40000 AND 50000;

-- Set membership
WHERE department_id IN (1,4,5);
WHERE department_id NOT IN (1,4,5);
```

### 3. Pattern Matching (LIKE)
```sql
-- Prefix
WHERE name LIKE 'J%';
-- Suffix
WHERE name LIKE '%on';
-- Substring
WHERE name LIKE '%houston%';
-- Exact length & position
WHERE name LIKE 'T_m';
```
- `%` : zero or more characters  
- `_` : exactly one character

### 4. Sorting (ORDER BY)
```sql
ORDER BY salary ASC;
ORDER BY salary DESC;
ORDER BY salary DESC, department_id ASC;
```

### 5. Pagination (LIMIT)
```sql
-- Top X
LIMIT 5;
-- Offset + Limit
LIMIT 2, 3;  -- skips first 2, returns next 3
```

### 6. Aggregate Functions
```sql
SELECT MIN(salary), MAX(salary) FROM employee;
SELECT COUNT(id) FROM employee;
SELECT AVG(salary), SUM(salary) FROM employee;
```

---

<<<<<<< HEAD
## IV. GROUP BY — Grouping Rows

`GROUP BY` collapses many rows into one summary row **per unique value** of the grouped column(s).  
It is almost always paired with an **aggregate function** (`COUNT`, `SUM`, `AVG`, `MIN`, `MAX`).

### Syntax
```sql
SELECT   column, AGG_FUNC(other_column)
FROM     table_name
WHERE    condition          -- filters BEFORE grouping
GROUP BY column
ORDER BY AGG_FUNC(...) DESC;
```

### Rules
| Rule | Detail |
|------|--------|
| Every column in `SELECT` must either be in `GROUP BY` **or** wrapped in an aggregate | `SELECT name, COUNT(*)` → `name` must be in `GROUP BY` |
| `WHERE` runs **before** `GROUP BY` | Use `HAVING` to filter groups after grouping |
| You can group by multiple columns | `GROUP BY dept, gender` |

### Examples
```sql
-- Total employees per department
SELECT   department_id, COUNT(*) AS total_employees
FROM     employee
GROUP BY department_id;

-- Average salary by gender
SELECT   gender, AVG(salary) AS avg_salary
FROM     employee
GROUP BY gender;

-- Sum of salary per department, sorted highest first
SELECT   department_id, SUM(salary) AS total_salary
FROM     employee
GROUP BY department_id
ORDER BY total_salary DESC;

-- Multi-column grouping: count per dept per gender
SELECT   department_id, gender, COUNT(*) AS headcount
FROM     employee
GROUP BY department_id, gender;

-- Only count non-NULL values (COUNT ignores NULLs)
SELECT   department_id, COUNT(supervisor_ssn) AS has_supervisor
FROM     employee
GROUP BY department_id;
```

---

## V. HAVING — Filtering Groups

`HAVING` is the **WHERE clause for groups**. It runs **after** `GROUP BY`, so you can filter on aggregate results.

### WHERE vs HAVING — Key Difference
| Clause | Filters | Runs |
|--------|---------|------|
| `WHERE` | Individual rows | **Before** grouping |
| `HAVING` | Grouped results | **After** grouping |

### Syntax
```sql
SELECT   column, AGG_FUNC(other)
FROM     table_name
WHERE    row_condition          -- optional row filter (before group)
GROUP BY column
HAVING   group_condition        -- filter on aggregated values
ORDER BY column;
```

### Examples
```sql
-- Departments with MORE than 3 employees
SELECT   department_id, COUNT(*) AS total
FROM     employee
GROUP BY department_id
HAVING   COUNT(*) > 3;

-- Departments where average salary exceeds 50 000
SELECT   department_id, AVG(salary) AS avg_sal
FROM     employee
GROUP BY department_id
HAVING   AVG(salary) > 50000;

-- WHERE + HAVING together:
-- Among full-time employees (where), show depts whose max salary > 70k (having)
SELECT   department_id, MAX(salary) AS max_sal
FROM     employee
WHERE    employment_type = 'Full-Time'
GROUP BY department_id
HAVING   MAX(salary) > 70000;

-- Departments with total payroll between 100k and 300k
SELECT   department_id, SUM(salary) AS payroll
FROM     employee
GROUP BY department_id
HAVING   SUM(salary) BETWEEN 100000 AND 300000;

-- Alias trick (MySQL allows referencing SELECT alias in HAVING)
SELECT   department_id, COUNT(*) AS headcount
FROM     employee
GROUP BY department_id
HAVING   headcount >= 2;
```

---

## VI. Subqueries — Queries Inside Queries

A **subquery** (inner query / nested query) is a `SELECT` statement embedded inside another SQL statement.  
The outer query uses the result of the inner query.

### Types at a Glance
| Type | Returns | Used In |
|------|---------|--------|
| Scalar subquery | Single value (1 row × 1 col) | `WHERE`, `SELECT`, `HAVING` |
| Row subquery | Single row | `WHERE row = (subquery)` |
| Table subquery | A full result set | `FROM` (derived table) |
| Correlated subquery | Re-runs per outer row | `WHERE EXISTS`, comparisons |

### 1 — Scalar Subquery (single value)
```sql
-- Employees who earn more than the overall average
SELECT name, salary
FROM   employee
WHERE  salary > (SELECT AVG(salary) FROM employee);

-- Employee(s) with the highest salary
SELECT name, salary
FROM   employee
WHERE  salary = (SELECT MAX(salary) FROM employee);
```

### 2 — IN / NOT IN Subquery
```sql
-- Employees who work in departments located in 'Houston'
SELECT name
FROM   employee
WHERE  department_id IN (
    SELECT dnumber
    FROM   department
    WHERE  dlocation = 'Houston'
);

-- Employees NOT managing any project
SELECT name
FROM   employee
WHERE  ssn NOT IN (SELECT manager_ssn FROM project);
```

### 3 — Correlated Subquery (runs per row)
```sql
-- Each employee's salary compared to their own department's average
SELECT name, salary, department_id
FROM   employee e1
WHERE  salary > (
    SELECT AVG(salary)
    FROM   employee e2
    WHERE  e2.department_id = e1.department_id
);
```

### 4 — EXISTS / NOT EXISTS
```sql
-- Departments that have at least one employee
SELECT dname
FROM   department d
WHERE  EXISTS (
    SELECT 1
    FROM   employee e
    WHERE  e.department_id = d.dnumber
);

-- Departments with NO employees
SELECT dname
FROM   department d
WHERE  NOT EXISTS (
    SELECT 1
    FROM   employee e
    WHERE  e.department_id = d.dnumber
);
```

### 5 — Derived Table (subquery in FROM)
```sql
-- Average of department averages (two-level aggregation)
SELECT AVG(dept_avg) AS overall_avg
FROM (
    SELECT department_id, AVG(salary) AS dept_avg
    FROM   employee
    GROUP BY department_id
) AS dept_summary;
```

### 6 — Subquery in SELECT column
```sql
-- Show each employee's salary and how it compares to max
SELECT name,
       salary,
       (SELECT MAX(salary) FROM employee) AS company_max
FROM   employee;
```

### 7 — Subquery with ALL / ANY
```sql
-- Employees earning more than EVERY employee in dept 5
SELECT name, salary
FROM   employee
WHERE  salary > ALL (
    SELECT salary FROM employee WHERE department_id = 5
);

-- Employees earning more than AT LEAST ONE employee in dept 5
SELECT name, salary
FROM   employee
WHERE  salary > ANY (
    SELECT salary FROM employee WHERE department_id = 5
);
```

### 8 — CTE (Common Table Expression) — cleaner subqueries
```sql
-- Same as derived table example but readable
WITH dept_avg AS (
    SELECT department_id, AVG(salary) AS avg_sal
    FROM   employee
    GROUP BY department_id
)
SELECT e.name, e.salary, d.avg_sal
FROM   employee e
JOIN   dept_avg d ON e.department_id = d.department_id
WHERE  e.salary > d.avg_sal;
```

---

## VII. JOINs — Combining Tables

A **JOIN** links rows from two (or more) tables based on a related column.

### Visual Summary
```
Table A     Table B
 ┌───┐       ┌───┐
 │ A │   ◄INNER►  │ B │  — only matching rows
 │ A │  ◄LEFT►    │   │  — ALL from A + matches from B
 │   │  ◄RIGHT►   │ B │  — matches from A + ALL from B
 │ A │  ◄FULL►    │ B │  — everything from both
 └───┘       └───┘
```

### 1 — INNER JOIN (most common)
Returns only rows **that match** in both tables.
```sql
-- Basic INNER JOIN
SELECT e.name, d.dname
FROM   employee e
INNER JOIN department d ON e.department_id = d.dnumber;

-- Three-table INNER JOIN
SELECT e.name, d.dname, p.pname
FROM   employee  e
INNER JOIN department d ON e.department_id = d.dnumber
INNER JOIN project    p ON p.department_id  = d.dnumber;
```

### 2 — LEFT JOIN (LEFT OUTER JOIN)
Returns **all rows from the LEFT table** + matching rows from the right (NULLs where no match).
```sql
-- All employees, even those with no department
SELECT e.name, d.dname
FROM   employee e
LEFT JOIN department d ON e.department_id = d.dnumber;

-- Find employees with NO department (anti-join pattern)
SELECT e.name
FROM   employee e
LEFT JOIN department d ON e.department_id = d.dnumber
WHERE  d.dnumber IS NULL;
```

### 3 — RIGHT JOIN (RIGHT OUTER JOIN)
Returns **all rows from the RIGHT table** + matching rows from the left.
```sql
-- All departments, even empty ones (no employees)
SELECT e.name, d.dname
FROM   employee e
RIGHT JOIN department d ON e.department_id = d.dnumber;

-- Departments with NO employees
SELECT d.dname
FROM   employee e
RIGHT JOIN department d ON e.department_id = d.dnumber
WHERE  e.ssn IS NULL;
```

### 4 — FULL OUTER JOIN
Returns **all rows from BOTH tables** (NULLs where no match). MySQL doesn't support it directly — use `UNION`.
```sql
-- MySQL workaround for FULL OUTER JOIN
SELECT e.name, d.dname
FROM   employee e
LEFT JOIN department d ON e.department_id = d.dnumber

UNION

SELECT e.name, d.dname
FROM   employee e
RIGHT JOIN department d ON e.department_id = d.dnumber;
```

### 5 — SELF JOIN
A table joined to **itself** — useful for hierarchical data (employee → supervisor).
```sql
-- Show each employee alongside their supervisor's name
SELECT e.name        AS employee,
       s.name        AS supervisor
FROM   employee e
LEFT JOIN employee s ON e.supervisor_ssn = s.ssn;
```

### 6 — CROSS JOIN (Cartesian Product)
Every row of A paired with every row of B — use carefully!
```sql
SELECT e.name, d.dname
FROM   employee e
CROSS JOIN department d;
-- Result: rows(employee) × rows(department)
```

### 7 — JOIN + GROUP BY + HAVING (combined power)
```sql
-- Department name + employee count, only depts with 2+ employees
SELECT   d.dname, COUNT(e.ssn) AS headcount
FROM     department d
LEFT JOIN employee e ON e.department_id = d.dnumber
GROUP BY d.dname
HAVING   COUNT(e.ssn) >= 2
ORDER BY headcount DESC;
```

### 8 — JOIN + Subquery
```sql
-- Employees whose salary is above their department's average
SELECT e.name, e.salary, a.avg_sal
FROM   employee e
JOIN (
    SELECT department_id, AVG(salary) AS avg_sal
    FROM   employee
    GROUP BY department_id
) a ON e.department_id = a.department_id
WHERE e.salary > a.avg_sal;
```

### JOIN Cheatsheet
| JOIN Type | Returns |
|-----------|---------|
| `INNER JOIN` | Only matching rows |
| `LEFT JOIN` | All left rows + matched right (NULL if no match) |
| `RIGHT JOIN` | All right rows + matched left (NULL if no match) |
| `FULL OUTER JOIN` | All rows from both (MySQL: use UNION) |
| `SELF JOIN` | Table joined to itself |
| `CROSS JOIN` | Every combination of both tables |

---

## IX. CASE Expression — Conditional Logic in SQL

The `CASE` expression works like an **if / else-if / else** inside a SQL query.  
It can appear in `SELECT`, `ORDER BY`, `GROUP BY`, `HAVING`, and `WHERE`.

### Two Forms

#### 1 — Simple CASE (compare one column to fixed values)
```sql
CASE column
    WHEN value1 THEN result1
    WHEN value2 THEN result2
    ELSE default_result
END
```

#### 2 — Searched CASE (evaluate any boolean condition)
```sql
CASE
    WHEN condition1 THEN result1
    WHEN condition2 THEN result2
    ELSE default_result
END
```

> **Rule:** Always include `ELSE` — without it, unmatched rows return `NULL`.

---

### CASE in SELECT — computed label column
```sql
-- Simple CASE: map gender code to full word
SELECT name,
       CASE gender
           WHEN 'M' THEN 'Male'
           WHEN 'F' THEN 'Female'
           ELSE 'Other'
       END AS gender_label
FROM employee;

-- Searched CASE: salary band labelling
SELECT name, salary,
       CASE
           WHEN salary >= 90000 THEN 'Senior'
           WHEN salary >= 60000 THEN 'Mid'
           WHEN salary >= 40000 THEN 'Junior'
           ELSE 'Intern'
       END AS salary_band
FROM employee;
```

### CASE in ORDER BY — custom sort order
```sql
-- Sort by custom priority: Engineering first, then Research, then everything else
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
```

### CASE in GROUP BY — group rows into custom buckets
```sql
-- Count employees per salary band
SELECT
    CASE
        WHEN salary >= 90000 THEN 'Senior'
        WHEN salary >= 60000 THEN 'Mid'
        WHEN salary >= 40000 THEN 'Junior'
        ELSE 'Intern'
    END AS salary_band,
    COUNT(*) AS headcount
FROM employee
GROUP BY salary_band
ORDER BY headcount DESC;
```

### CASE inside Aggregate Functions — conditional counting
```sql
-- Count male vs female employees in ONE row (pivot-style)
SELECT
    COUNT(CASE WHEN gender = 'M' THEN 1 END) AS male_count,
    COUNT(CASE WHEN gender = 'F' THEN 1 END) AS female_count,
    SUM(CASE WHEN gender = 'M' THEN salary ELSE 0 END) AS male_payroll,
    SUM(CASE WHEN gender = 'F' THEN salary ELSE 0 END) AS female_payroll
FROM employee;
```

### CASE with NULL handling
```sql
-- CASE is NULL-safe when you use IS NULL explicitly
SELECT name,
       CASE
           WHEN department_id IS NULL THEN 'Unassigned'
           ELSE 'Assigned'
       END AS dept_status
FROM employee;
```

### CASE in HAVING
```sql
-- Departments where the headcount label (derived by CASE logic) is relevant
-- Example: flag depts with > 2 members as 'Large'
SELECT   department_id,
         COUNT(*) AS headcount,
         CASE WHEN COUNT(*) > 2 THEN 'Large' ELSE 'Small' END AS size_label
FROM     employee
GROUP BY department_id
HAVING   COUNT(*) > 1;
```

### CASE Cheatsheet
| Use | Syntax hint |
|-----|-------------|
| Label a column | `SELECT CASE WHEN ... THEN ... END AS label` |
| Custom sort | `ORDER BY CASE WHEN ... THEN 1 ELSE 2 END` |
| Bucket grouping | `GROUP BY CASE WHEN ... END` |
| Conditional count | `COUNT(CASE WHEN ... THEN 1 END)` |
| Conditional sum | `SUM(CASE WHEN ... THEN col ELSE 0 END)` |
| NULL check | `CASE WHEN col IS NULL THEN ...` |

---

## X. Execution Order (Full Reference)

SQL processes clauses in this order — critical for understanding WHERE vs HAVING:

```
1. FROM / JOIN      — identify tables & combine
2. WHERE            — filter individual rows
3. GROUP BY         — group remaining rows
4. HAVING           — filter groups
5. SELECT           — pick columns & compute aliases (CASE runs here)
6. DISTINCT         — remove duplicates
7. ORDER BY         — sort
8. LIMIT / OFFSET   — paginate
```

> **Tip:** Because `SELECT` runs after `GROUP BY` / `HAVING`, you **cannot** use a `SELECT` alias inside `WHERE` or `HAVING` (except in MySQL which is more lenient). `CASE` expressions in `SELECT` are evaluated at step 5.

---

*End of SQL Master Cheatsheet — see [`everything.sql`](./everything.sql) for all runnable examples.*
=======
>>>>>>> f4662b0d7a9f663f7988cc561d2a1f19f1b8861f
