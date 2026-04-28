# JOIN Practice — University Schema

## Schema Reference

| Table | Key Columns |
|-------|-------------|
| `student` | ID, name, dept_name, tot_cred |
| `instructor` | ID, name, dept_name, salary |
| `course` | course_id, title, dept_name, credits |
| `section` | course_id, sec_id, semester, year, building, room_number, time_slot_id |
| `takes` | ID, course_id, sec_id, semester, year, grade |
| `teaches` | ID, course_id, sec_id, semester, year |
| `advisor` | s_id, i_id |
| `prereq` | course_id, prereq_id |
| `department` | dept_name, building, budget |
| `time_slot` | time_slot_id, day, start_time, end_time |
| `classroom` | building, room_number, capacity |

---

## Basic Joins

---

### Q1. List All Students and Their Departments

```sql
SELECT s.ID, s.name, d.dept_name, d.building
FROM   student s
JOIN   department d ON s.dept_name = d.dept_name;
```

**Explanation:** `student` stores only the department name as a foreign key. Joining with `department` lets you pull in the full department record (building, budget, etc.). INNER JOIN is used here so only students with a valid department are returned.

---

### Q2. Find Courses and Their Instructors

```sql
SELECT c.course_id, c.title, i.name AS instructor_name
FROM   course c
JOIN   teaches t  ON c.course_id = t.course_id
JOIN   instructor i ON t.ID = i.ID;
```

**Explanation:** There is no direct link between `course` and `instructor`. The bridge is `teaches`, which records which instructor (ID) taught which course section. Two JOINs are needed: `course -> teaches -> instructor`.

---

### Q3. Get All Sections for a Given Course (CS-101)

```sql
SELECT s.sec_id, s.semester, s.year, s.building, s.room_number
FROM   section s
WHERE  s.course_id = 'CS-101';
```

**Explanation:** `section` holds all scheduled offerings of a course. Filtering by `course_id = 'CS-101'` returns every semester/year/room combination that course has been offered in. No join is strictly needed here since `course_id` lives directly in `section`.

---

### Q4. List All Instructors and Their Teaching Sections

```sql
SELECT i.ID, i.name, t.course_id, t.sec_id, t.semester, t.year
FROM   instructor i
JOIN   teaches t ON i.ID = t.ID;
```

**Explanation:** `teaches` is the participation table between `instructor` and `section`. Joining on `i.ID = t.ID` gives every section each instructor is assigned to. Instructors not teaching anything will not appear (INNER JOIN).

---

### Q5. Find Students Enrolled in a Specific Course (BIO-101)

```sql
SELECT s.ID, s.name
FROM   student s
JOIN   takes t ON s.ID = t.ID
WHERE  t.course_id = 'BIO-101';
```

**Explanation:** `takes` is the enrollment table linking students to course sections. Joining `student` with `takes` on student ID, then filtering by `course_id`, returns every student who enrolled in that course regardless of semester or year.

---

## Intermediate Joins

---

### Q6. Find Students and Their Advisors

```sql
SELECT s.ID   AS student_id,
       s.name AS student_name,
       a.i_id AS advisor_id,
       i.name AS advisor_name
FROM   student s
JOIN   advisor a    ON s.ID   = a.s_id
JOIN   instructor i ON a.i_id = i.ID;
```

**Explanation:** `advisor` is a pure relationship table holding only `s_id` (student) and `i_id` (instructor). Two JOINs chain student -> advisor -> instructor to resolve both names. Students without an advisor are excluded by the INNER JOINs.

---

### Q7. Get Courses with Prerequisites

```sql
SELECT c.course_id, c.title, p.prereq_id
FROM   course c
JOIN   prereq p ON c.course_id = p.course_id;
```

**Explanation:** `prereq` stores prerequisite relationships as `(course_id, prereq_id)` pairs. Joining `course` to `prereq` returns only courses that have at least one prerequisite. Courses with no prerequisites are excluded.

---

### Q8. List Departments and Their Courses

```sql
SELECT d.dept_name, c.title
FROM   department d
JOIN   course c ON d.dept_name = c.dept_name;
```

**Explanation:** `course` has a `dept_name` foreign key referencing `department`. Joining on that column pairs each department with every course it owns. Departments with no courses are excluded (INNER JOIN).

---

### Q9. Find Courses Taught by a Specific Instructor (ID 83821)

```sql
SELECT c.course_id, c.title
FROM   teaches t
JOIN   course c ON t.course_id = c.course_id
WHERE  t.ID = '83821';
```

**Explanation:** Filter `teaches` by instructor ID to get only that instructor's course records, then join to `course` to retrieve the human-readable title. The WHERE clause applies before the join result is returned.

---

### Q10. Show Students with Their Grades in a Specific Course (CS-319)

```sql
SELECT s.ID, s.name, t.grade
FROM   takes t
JOIN   student s ON t.ID = s.ID
WHERE  t.course_id = 'CS-319';
```

**Explanation:** `takes` holds grades per student per course section. Filtering by `course_id = 'CS-319'` scopes the result, and joining with `student` replaces the raw ID with the student's name.

---

## Advanced Joins

---

### Q11. List Students Who Took All Courses in a Department (Comp. Sci.)

```sql
SELECT s.ID, s.name
FROM   student s
JOIN   takes t    USING(ID)
JOIN   course c   ON t.course_id = c.course_id
WHERE  c.dept_name = 'Comp. Sci.'
GROUP BY s.ID, s.name
HAVING COUNT(DISTINCT c.course_id) = (
    SELECT COUNT(DISTINCT course_id)
    FROM   course
    WHERE  dept_name = 'Comp. Sci.'
);
```

**Explanation:** The subquery counts how many distinct CS courses exist. The outer query counts how many distinct CS courses each student has taken. `HAVING` keeps only students where both counts match, meaning they covered every CS course. `USING(ID)` is shorthand for `ON student.ID = takes.ID` when both tables share the same column name.

---

### Q12. Find Instructors Teaching Multiple Courses

```sql
SELECT  t.ID,
        COUNT(DISTINCT t.course_id) AS course_count
FROM    teaches t
GROUP BY t.ID
HAVING  COUNT(DISTINCT t.course_id) > 1;
```

**Explanation:** Group `teaches` by instructor ID and count distinct courses. `HAVING > 1` keeps only those teaching more than one. `DISTINCT` is important because the same course can appear in multiple semesters/sections.

---

### Q13. Find Students with Advisors in the Comp. Sci. Department

```sql
SELECT s.ID, s.name, i.name AS advisor_name
FROM   student s
JOIN   advisor a    ON s.ID   = a.s_id
JOIN   instructor i ON a.i_id = i.ID
WHERE  i.dept_name = 'Comp. Sci.';
```

**Explanation:** Same three-table chain as Q6, with an added `WHERE` to filter by the advisor's department. Only students whose assigned advisor belongs to Comp. Sci. are returned.

---

### Q14. List Departments with No Courses Offered

```sql
SELECT d.dept_name
FROM   department d
LEFT JOIN course c ON d.dept_name = c.dept_name
WHERE  c.course_id IS NULL;
```

**Explanation:** A LEFT JOIN keeps all departments regardless of whether a matching course exists. When there is no matching course, all `course` columns are NULL. Filtering `WHERE course_id IS NULL` isolates departments with zero courses -- this is the classic anti-join pattern.

---

### Q15. Find the Average Grade of Students in Each Course

Since grades are stored as characters (A, B+, etc.), we convert them to GPA points using CASE:

```sql
SELECT
    t.course_id,
    c.title,
    AVG(
        CASE t.grade
            WHEN 'A'  THEN 4.0
            WHEN 'A-' THEN 3.7
            WHEN 'B+' THEN 3.3
            WHEN 'B'  THEN 3.0
            WHEN 'B-' THEN 2.7
            WHEN 'C+' THEN 2.3
            WHEN 'C'  THEN 2.0
            WHEN 'C-' THEN 1.7
            WHEN 'D+' THEN 1.3
            WHEN 'D'  THEN 1.0
            WHEN 'F'  THEN 0.0
            ELSE NULL
        END
    ) AS average_grade
FROM   takes t
JOIN   course c ON t.course_id = c.course_id
GROUP BY t.course_id, c.title;
```

**Explanation:** `AVG()` requires numeric input. Since `grade` is a VARCHAR (e.g. 'A', 'B+'), a CASE expression maps each letter grade to its GPA equivalent before averaging. `ELSE NULL` ensures incomplete/withdrawn grades are ignored by AVG (AVG skips NULLs automatically).

---

## Expert Joins

---

### Q16. Find the Most Popular Time Slot for Each Course

```sql
SELECT   course_id, time_slot_id, COUNT(*) AS frequency
FROM     section
GROUP BY course_id, time_slot_id
ORDER BY course_id, frequency DESC;
```

**Explanation:** Each row in `section` is a scheduled offering with a `time_slot_id`. Grouping by both `course_id` and `time_slot_id` counts how often each time slot appears for each course. Ordering by `frequency DESC` within each course surfaces the most-used slot at the top.

---

### Q17. List Students with the Highest Number of Credits in Each Department

**Approach 1 -- Correlated subquery:**
```sql
SELECT dept_name, ID, name, tot_cred AS max_credits
FROM   student s
WHERE  tot_cred = (
    SELECT MAX(tot_cred)
    FROM   student
    WHERE  dept_name = s.dept_name
);
```

**Approach 2 -- JOIN with derived table:**
```sql
SELECT s.dept_name, s.ID, s.name, s.tot_cred AS max_credits
FROM   student s
JOIN (
    SELECT dept_name, MAX(tot_cred) AS max_credit
    FROM   student
    GROUP BY dept_name
) dept_max
ON s.dept_name = dept_max.dept_name
AND s.tot_cred = dept_max.max_credit;
```

**Explanation:** Both approaches find the per-department max credits and then match students against that value. Approach 1 uses a correlated subquery that reruns for each student row. Approach 2 computes max credits once as a derived table and joins against it -- generally more efficient. Note: if two students tie for max credits in a department, both are returned.

---

### Q18. Find Courses Not Taught in a Specific Semester (Spring 2018)

```sql
SELECT c.course_id, c.title
FROM   course c
LEFT JOIN section s
    ON  s.course_id = c.course_id
    AND s.semester  = 'Spring'
    AND s.year      = 2018
WHERE  s.course_id IS NULL;
```

**Explanation:** The ON clause restricts the join to Spring 2018 sections only, not the entire `section` table. Courses with no Spring 2018 section will have NULL in all `section` columns after the LEFT JOIN. `WHERE s.course_id IS NULL` then filters to only those courses. Placing the semester/year filter in ON (not WHERE) is critical -- moving it to WHERE would turn the LEFT JOIN into an INNER JOIN.

---

### Q19. Find Departments with the Most Courses Taught

```sql
SELECT   dept_name, COUNT(DISTINCT course_id) AS course_count
FROM     course
GROUP BY dept_name
ORDER BY course_count DESC;
```

**Explanation:** Each course belongs to one department via `dept_name`. Grouping by `dept_name` and counting distinct `course_id` values gives the number of unique courses per department. `ORDER BY course_count DESC` puts the busiest departments first.
