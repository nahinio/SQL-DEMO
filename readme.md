# Google Gemini - SQL Master Cheatsheet

A comprehensive, visually clean reference for **Data Definition Language (DDL)**, **Data Manipulation Language (DML)**, and **Data Retrieval queries** in MySQL.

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

## III. Data Retrieval (SELECT & Filtering)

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

**Designed for readability, quick reference, and exam/lab use.**

