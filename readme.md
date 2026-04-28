# SQL Cheatsheet

> Runnable examples: [`everything.sql`](./everything.sql)
> JOIN practice (19 questions + answers): [`Join-Practice/join-practice.md`](./Join-Practice/join-practice.md)

---

## I. Data Definition Language (DDL)

### 1. Database Operations
```sql
CREATE DATABASE IF NOT EXISTS database_name;
DROP DATABASE database_name;
```

### 2. Table Creation & Constraints

**Common Datatypes:**
| Type | Description |
|------|-------------|
| `INT` | Whole numbers |
| `DECIMAL(total, decimals)` | Exact fractional numbers |
| `FLOAT(total, decimals)` | Floating-point numbers |
| `VARCHAR(max)` | Strings / text |
| `DATE` | YYYY-MM-DD |
| `DATETIME` | CCYY-MM-DD hh:mm:ss |

```sql
-- Basic table
CREATE TABLE table_name (
    attribute1 datatype(size),
    attribute2 datatype(size),
    constraint_name constraint_type
);

-- Single primary key
CREATE TABLE student (
    id INT PRIMARY KEY
);

-- Composite primary key
CREATE TABLE dependent (
    essn INT,
    dependent_name VARCHAR(15),
    PRIMARY KEY (essn, dependent_name)
);

-- Foreign keys
CONSTRAINT fk_course FOREIGN KEY (course_taken) REFERENCES course(course_code);
FOREIGN KEY (essn) REFERENCES employee(ssn) ON DELETE CASCADE;
FOREIGN KEY (dno)  REFERENCES department(dnumber) ON DELETE SET NULL;
```

### 3. Table Alterations
```sql
-- Add columns
ALTER TABLE table_name ADD COLUMN column_name datatype AFTER existing_column;
ALTER TABLE table_name ADD COLUMN (col1 datatype, col2 datatype);

-- Modify column
ALTER TABLE table_name MODIFY COLUMN column_name new_datatype;
ALTER TABLE table_name CHANGE COLUMN old_name new_name datatype;

-- Drop column / rename table
ALTER TABLE table_name DROP COLUMN column_name;
ALTER TABLE old_tablename RENAME new_tablename;

-- AUTO_INCREMENT / defaults
ALTER TABLE table_name MODIFY id INT AUTO_INCREMENT;
ALTER TABLE table_name ALTER column_name SET DEFAULT value;
ALTER TABLE table_name ALTER column_name DROP DEFAULT;
```

**Datatype change warnings:**
| From | To | Risk |
|------|----|------|
| `VARCHAR` | `INT` | Text lost |
| `FLOAT` | `INT` | Decimals truncated |
| `VARCHAR(100)` | `VARCHAR(5)` | Text cut off |
| `DATETIME` | `VARCHAR` | Becomes string |

### 4. Drop Tables
```sql
DROP TABLE table_name;
-- Drop child tables before parent tables when foreign keys exist.
```

---

## II. Data Manipulation Language (DML)

### 1. Insert
```sql
INSERT INTO table_name (col1, col2) VALUES (value1, value2);
INSERT INTO table_name VALUES (value1, value2, value3);
```

### 2. Update
```sql
UPDATE table_name
SET column_name = new_value
WHERE condition;
-- Omitting WHERE updates ALL rows.
```

### 3. Delete
```sql
DELETE FROM table_name WHERE condition;
-- Omitting WHERE deletes ALL rows.
-- Cannot delete a parent row with existing child records unless ON DELETE CASCADE is set.
```

---

## III. Safe Mode (SQL_SAFE_UPDATES)

```sql
SELECT @@SQL_SAFE_UPDATES;  -- 1 = ON, 0 = OFF
SET SQL_SAFE_UPDATES = 0;   -- disable
SET SQL_SAFE_UPDATES = 1;   -- re-enable
```

| Blocked | Allowed |
|---------|---------|
| `UPDATE employee SET salary = 50000` (no WHERE) | `UPDATE ... WHERE ssn = 123456789` (PK) |
| `DELETE FROM employee` (no WHERE) | `DELETE ... WHERE ssn = 123456789` (PK) |
| `UPDATE ... WHERE name = 'Alice'` (non-key) | `DELETE ... WHERE salary < 0 LIMIT 1` |

**Safe pattern:**
```sql
SET SQL_SAFE_UPDATES = 0;
UPDATE employee SET bonus = 0;
SET SQL_SAFE_UPDATES = 1;
```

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
WHERE name = 'John Smith';
WHERE salary >= 30000 AND gender = 'M';
WHERE salary BETWEEN 40000 AND 50000;
WHERE salary NOT BETWEEN 40000 AND 50000;
WHERE department_id IN (1, 4, 5);
WHERE department_id NOT IN (1, 4, 5);
```

### 3. Pattern Matching (LIKE)
```sql
WHERE name LIKE 'J%';        -- starts with J
WHERE name LIKE '%on';       -- ends with on
WHERE name LIKE '%houston%'; -- contains houston
WHERE name LIKE 'T_m';       -- T, one char, m
```
- `%` : zero or more characters
- `_` : exactly one character

### 4. Sorting & Pagination
```sql
ORDER BY salary ASC;
ORDER BY salary DESC, department_id ASC;

LIMIT 5;
LIMIT 2, 3;  -- skip 2, return next 3
```

### 5. Aggregate Functions
```sql
SELECT MIN(salary), MAX(salary), COUNT(id), AVG(salary), SUM(salary) FROM employee;
```

---

## V. GROUP BY

```sql
SELECT   column, AGG_FUNC(other_column)
FROM     table_name
WHERE    condition          -- filters BEFORE grouping
GROUP BY column
ORDER BY AGG_FUNC(...) DESC;
```

**Rules:**
- Every `SELECT` column must be in `GROUP BY` or wrapped in an aggregate.
- `WHERE` runs before grouping; use `HAVING` to filter after.
- Multiple columns allowed: `GROUP BY dept, gender`.

```sql
-- Count per department
SELECT   department_id, COUNT(*) AS total
FROM     employee
GROUP BY department_id;

-- Average salary by gender
SELECT   gender, AVG(salary) AS avg_salary
FROM     employee
GROUP BY gender;

-- Multi-column grouping
SELECT   department_id, gender, COUNT(*) AS headcount
FROM     employee
GROUP BY department_id, gender;
```

---

## VI. HAVING

| Clause | Filters | Runs |
|--------|---------|------|
| `WHERE` | Individual rows | Before grouping |
| `HAVING` | Grouped results | After grouping |

```sql
SELECT   column, AGG_FUNC(other)
FROM     table_name
WHERE    row_condition
GROUP BY column
HAVING   group_condition
ORDER BY column;
```

```sql
-- Departments with more than 3 employees
SELECT   department_id, COUNT(*) AS total
FROM     employee
GROUP BY department_id
HAVING   COUNT(*) > 3;

-- WHERE + HAVING together
SELECT   department_id, MAX(salary) AS max_sal
FROM     employee
WHERE    employment_type = 'Full-Time'
GROUP BY department_id
HAVING   MAX(salary) > 70000;
```

---

## VII. Subqueries

| Type | Returns | Used In |
|------|---------|---------|
| Scalar | Single value | `WHERE`, `SELECT`, `HAVING` |
| IN / NOT IN | A list | `WHERE col IN (subquery)` |
| Correlated | Re-runs per outer row | `WHERE EXISTS`, comparisons |
| Derived table | Full result set | `FROM` |

```sql
-- Scalar: employees earning above average
SELECT name, salary FROM employee
WHERE  salary > (SELECT AVG(salary) FROM employee);

-- IN: employees in Houston departments
SELECT name FROM employee
WHERE  department_id IN (
    SELECT dnumber FROM department WHERE dlocation = 'Houston'
);

-- Correlated: salary above own department's average
SELECT name, salary, department_id
FROM   employee e1
WHERE  salary > (
    SELECT AVG(salary) FROM employee e2
    WHERE  e2.department_id = e1.department_id
);

-- EXISTS: departments with at least one employee
SELECT dname FROM department d
WHERE  EXISTS (
    SELECT 1 FROM employee e WHERE e.department_id = d.dnumber
);

-- Derived table
SELECT AVG(dept_avg) AS overall_avg
FROM (
    SELECT department_id, AVG(salary) AS dept_avg
    FROM   employee
    GROUP BY department_id
) AS dept_summary;

-- ALL / ANY
SELECT name, salary FROM employee
WHERE  salary > ALL (SELECT salary FROM employee WHERE department_id = 5);

SELECT name, salary FROM employee
WHERE  salary > ANY (SELECT salary FROM employee WHERE department_id = 5);

-- CTE
WITH dept_avg AS (
    SELECT department_id, AVG(salary) AS avg_sal
    FROM   employee GROUP BY department_id
)
SELECT e.name, e.salary, d.avg_sal
FROM   employee e
JOIN   dept_avg d ON e.department_id = d.department_id
WHERE  e.salary > d.avg_sal;
```

---

## VIII. JOINs

| JOIN Type | Returns |
|-----------|---------|
| `INNER JOIN` | Only matching rows |
| `LEFT JOIN` | All left + matched right (NULL if no match) |
| `RIGHT JOIN` | All right + matched left (NULL if no match) |
| `FULL OUTER JOIN` | All rows from both (MySQL: use UNION) |
| `SELF JOIN` | Table joined to itself |
| `CROSS JOIN` | Every combination of both tables |

```sql
-- INNER JOIN
SELECT e.name, d.dname
FROM   employee e
INNER JOIN department d ON e.department_id = d.dnumber;

-- LEFT JOIN (all employees, even without a department)
SELECT e.name, d.dname
FROM   employee e
LEFT JOIN department d ON e.department_id = d.dnumber;

-- Anti-join: employees with NO department
SELECT e.name FROM employee e
LEFT JOIN department d ON e.department_id = d.dnumber
WHERE  d.dnumber IS NULL;

-- RIGHT JOIN
SELECT e.name, d.dname
FROM   employee e
RIGHT JOIN department d ON e.department_id = d.dnumber;

-- FULL OUTER JOIN (MySQL workaround)
SELECT e.name, d.dname FROM employee e LEFT  JOIN department d ON e.department_id = d.dnumber
UNION
SELECT e.name, d.dname FROM employee e RIGHT JOIN department d ON e.department_id = d.dnumber;

-- SELF JOIN
SELECT e.name AS employee, s.name AS supervisor
FROM   employee e
LEFT JOIN employee s ON e.supervisor_ssn = s.ssn;

-- CROSS JOIN
SELECT e.name, d.dname FROM employee e CROSS JOIN department d;

-- JOIN + GROUP BY + HAVING
SELECT   d.dname, COUNT(e.ssn) AS headcount
FROM     department d
LEFT JOIN employee e ON e.department_id = d.dnumber
GROUP BY d.dname
HAVING   COUNT(e.ssn) >= 2
ORDER BY headcount DESC;
```

---

## IX. CASE Expression

```sql
-- Simple CASE
CASE column
    WHEN value1 THEN result1
    WHEN value2 THEN result2
    ELSE default_result
END

-- Searched CASE
CASE
    WHEN condition1 THEN result1
    WHEN condition2 THEN result2
    ELSE default_result
END
```

```sql
-- In SELECT: label column
SELECT name,
       CASE gender WHEN 'M' THEN 'Male' WHEN 'F' THEN 'Female' ELSE 'Other' END AS gender_label
FROM employee;

-- Salary bands
SELECT name, salary,
       CASE
           WHEN salary >= 90000 THEN 'Senior'
           WHEN salary >= 60000 THEN 'Mid'
           WHEN salary >= 40000 THEN 'Junior'
           ELSE 'Intern'
       END AS salary_band
FROM employee;

-- In ORDER BY: custom sort
ORDER BY CASE d.dname WHEN 'Engineering' THEN 1 WHEN 'Research' THEN 2 ELSE 3 END, e.name ASC;

-- In GROUP BY: bucket grouping
SELECT CASE WHEN salary >= 90000 THEN 'Senior' WHEN salary >= 60000 THEN 'Mid' ELSE 'Junior' END AS band,
       COUNT(*) AS headcount
FROM employee GROUP BY band;

-- Conditional aggregation (pivot)
SELECT COUNT(CASE WHEN gender = 'M' THEN 1 END) AS male_count,
       COUNT(CASE WHEN gender = 'F' THEN 1 END) AS female_count,
       SUM(CASE WHEN gender = 'M' THEN salary ELSE 0 END) AS male_payroll
FROM employee;

-- NULL check
SELECT name,
       CASE WHEN department_id IS NULL THEN 'Unassigned' ELSE 'Assigned' END AS dept_status
FROM employee;
```

| Use | Syntax |
|-----|--------|
| Label a column | `SELECT CASE WHEN ... THEN ... END AS label` |
| Custom sort | `ORDER BY CASE WHEN ... THEN 1 ELSE 2 END` |
| Bucket grouping | `GROUP BY CASE WHEN ... END` |
| Conditional count | `COUNT(CASE WHEN ... THEN 1 END)` |
| Conditional sum | `SUM(CASE WHEN ... THEN col ELSE 0 END)` |
| NULL check | `CASE WHEN col IS NULL THEN ...` |

---

## X. Execution Order

```
1. FROM / JOIN   -- identify and combine tables
2. WHERE         -- filter rows
3. GROUP BY      -- group rows
4. HAVING        -- filter groups
5. SELECT        -- compute columns and aliases
6. DISTINCT      -- remove duplicates
7. ORDER BY      -- sort
8. LIMIT/OFFSET  -- paginate
```

> `WHERE` cannot use `SELECT` aliases (runs before step 5). `HAVING` can reference aliases in MySQL.
