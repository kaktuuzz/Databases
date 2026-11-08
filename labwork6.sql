

-- Part 1: Database Setup

DROP TABLE IF EXISTS projects;
DROP TABLE IF EXISTS employees;
DROP TABLE IF EXISTS departments;


CREATE TABLE employees (
    emp_id INT PRIMARY KEY,
    emp_name VARCHAR(50),
    dept_id INT,
    salary DECIMAL(10, 2)
);


CREATE TABLE departments (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(50),
    location VARCHAR(50)
);


CREATE TABLE projects (
    project_id INT PRIMARY KEY,
    project_name VARCHAR(50),
    dept_id INT,
    budget DECIMAL(10, 2)
);



INSERT INTO employees (emp_id, emp_name, dept_id, salary) VALUES
(1, 'John Smith', 101, 50000),
(2, 'Jane Doe', 102, 60000),
(3, 'Mike Johnson', 101, 55000),
(4, 'Sarah Williams', 103, 65000),
(5, 'Tom Brown', NULL, 45000);


INSERT INTO departments (dept_id, dept_name, location) VALUES
(101, 'IT', 'Building A'),
(102, 'HR', 'Building B'),
(103, 'Finance', 'Building C'),
(104, 'Marketing', 'Building D');


INSERT INTO projects (project_id, project_name, dept_id, budget) VALUES
(1, 'Website Redesign', 101, 100000),
(2, 'Employee Training', 102, 50000),
(3, 'Budget Analysis', 103, 75000),
(4, 'Cloud Migration', 101, 150000),
(5, 'AI Research', NULL, 200000);



-- Part 2: CROSS JOIN Exercises


-- Exercise 2.1: Basic CROSS JOIN
SELECT e.emp_name, d.dept_name
FROM employees e CROSS JOIN departments d;

/*
Question: How many rows does the result contain? Calculate N x M where N = number of employees, M = number of departments.
Answer: 20 rows (5 employees * 4 departments = 20).
*/

-- Exercise 2.2: Alternative CROSS JOIN Syntax
-- a) Comma notation:
SELECT e.emp_name, d.dept_name
FROM employees e, departments d;

-- b) INNER JOIN with TRUE condition:
SELECT e.emp_name, d.dept_name
FROM employees e
INNER JOIN departments d ON TRUE;

-- Exercise 2.3: Practical CROSS JOIN
-- Create a schedule showing all employees paired with all projects
SELECT e.emp_name, p.project_name
FROM employees e
CROSS JOIN projects p;



-- Part 3: INNER JOIN Exercises


-- Exercise 3.1: Basic INNER JOIN with ON
SELECT e.emp_name, d.dept_name, d.location
FROM employees e
INNER JOIN departments d ON e.dept_id = d.dept_id;

/*
Question: How many rows are returned? Why is Tom Brown not included?
Answer: 4 rows are returned. Tom Brown is not included because his dept_id is NULL, so he does not match any row in the departments table.
*/

-- Exercise 3.2: INNER JOIN with USING
SELECT emp_name, dept_name, location
FROM employees
INNER JOIN departments USING (dept_id);

/*
Question: What's the difference in output columns compared to the ON version?
Answer: When using USING (dept_id), the join column dept_id appears only once in the result set (if selected as *) without needing table prefixes, whereas ON keeps separate columns for each table.
*/

-- Exercise 3.3: NATURAL INNER JOIN
SELECT emp_name, dept_name, location
FROM employees
NATURAL INNER JOIN departments;

-- Exercise 3.4: Multi-table INNER JOIN
SELECT e.emp_name, d.dept_name, p.project_name
FROM employees e
INNER JOIN departments d ON e.dept_id = d.dept_id
INNER JOIN projects p ON d.dept_id = p.dept_id;



-- Part 4: LEFT JOIN Exercises

-- Exercise 4.1: Basic LEFT JOIN
SELECT e.emp_name, e.dept_id AS emp_dept, d.dept_id AS dept_dept, d.dept_name
FROM employees e
LEFT JOIN departments d ON e.dept_id = d.dept_id;

/*
Question: How is Tom Brown represented in the results?
Answer: Tom Brown is included in the result set, but all columns coming from the departments table (dept_dept and dept_name) are populated with NULL values.
*/

-- Exercise 4.2: LEFT JOIN with USING
SELECT emp_name, dept_id, dept_name
FROM employees
LEFT JOIN departments USING (dept_id);

-- Exercise 4.3: Find Unmatched Records
SELECT e.emp_name, e.dept_id
FROM employees e
LEFT JOIN departments d ON e.dept_id = d.dept_id
WHERE d.dept_id IS NULL;

-- Exercise 4.4: LEFT JOIN with Aggregation
SELECT d.dept_name, COUNT(e.emp_id) AS employee_count
FROM departments d
LEFT JOIN employees e ON d.dept_id = e.dept_id
GROUP BY d.dept_id, d.dept_name
ORDER BY employee_count DESC;



-- Part 5: RIGHT JOIN Exercises


-- Exercise 5.1: Basic RIGHT JOIN
SELECT e.emp_name, d.dept_name
FROM employees e
RIGHT JOIN departments d ON e.dept_id = d.dept_id;

-- Exercise 5.2: Convert to LEFT JOIN
SELECT e.emp_name, d.dept_name
FROM departments d
LEFT JOIN employees e ON e.dept_id = d.dept_id;

-- Exercise 5.3: Find Departments Without Employees
SELECT d.dept_name, d.location
FROM employees e
RIGHT JOIN departments d ON e.dept_id = d.dept_id
WHERE e.emp_id IS NULL;



-- Part 6: FULL JOIN Exercises


-- Exercise 6.1: Basic FULL JOIN
SELECT e.emp_name, e.dept_id AS emp_dept, d.dept_id AS dept_dept, d.dept_name
FROM employees e
FULL JOIN departments d ON e.dept_id = d.dept_id;

/*
Question: Which records have NULL values on the left side? Which have NULL on the right side?
Answer: 
- NULL on the left side (employee side): Marketing department (dept_id 104), because it has no assigned employees.
- NULL on the right side (department side): Tom Brown, because he has no assigned department (dept_id IS NULL).
*/

-- Exercise 6.2: FULL JOIN with Projects
SELECT d.dept_name, p.project_name, p.budget
FROM departments d
FULL JOIN projects p ON d.dept_id = p.dept_id;

-- Exercise 6.3: Find Orphaned Records
SELECT
    CASE
        WHEN e.emp_id IS NULL THEN 'Department without employees'
        WHEN d.dept_id IS NULL THEN 'Employee without department'
        ELSE 'Matched'
    END AS record_status,
    e.emp_name,
    d.dept_name
FROM employees e
FULL JOIN departments d ON e.dept_id = d.dept_id
WHERE e.emp_id IS NULL OR d.dept_id IS NULL;



-- Part 7: ON vs WHERE Clause


-- Exercise 7.1: Filtering in ON Clause (Outer Join)
-- Query 1: Filter in ON clause
SELECT e.emp_name, d.dept_name, e.salary
FROM employees e
LEFT JOIN departments d ON e.dept_id = d.dept_id AND d.location = 'Building A';

-- Exercise 7.2: Filtering in WHERE Clause (Outer Join)
-- Query 2: Filter in WHERE clause
SELECT e.emp_name, d.dept_name, e.salary
FROM employees e
LEFT JOIN departments d ON e.dept_id = d.dept_id
WHERE d.location = 'Building A';

/*
Question: Compare the results of Query 1 and Query 2. Explain the difference.
Answer: 
- Query 1 (ON clause): Applies the filter BEFORE the join. All 5 employees are preserved in the output. Only departments located in 'Building A' are matched; employees in other departments get NULL for dept_name.
- Query 2 (WHERE clause): Applies the filter AFTER the join. It filters out rows where d.location is not 'Building A' or is NULL, effectively converting the LEFT JOIN into an INNER JOIN and returning only John Smith and Mike Johnson.
*/

-- Exercise 7.3: ON vs WHERE with INNER JOIN
-- Query 1: Filter in ON clause
SELECT e.emp_name, d.dept_name, e.salary
FROM employees e
INNER JOIN departments d ON e.dept_id = d.dept_id AND d.location = 'Building A';

-- Query 2: Filter in WHERE clause
SELECT e.emp_name, d.dept_name, e.salary
FROM employees e
INNER JOIN departments d ON e.dept_id = d.dept_id
WHERE d.location = 'Building A';

/*
Question: Is there any difference in results? Why or why not?
Answer: There is NO difference in results for INNER JOIN. In an inner join, a row must satisfy both join conditions and logical filters to be included, regardless of whether conditions are placed in the ON or WHERE clause.
*/



-- Part 8: Complex JOIN Scenarios

-- Exercise 8.1: Multiple Joins with Different Types
SELECT
    d.dept_name,
    e.emp_name,
    e.salary,
    p.project_name,
    p.budget
FROM departments d
LEFT JOIN employees e ON d.dept_id = e.dept_id
LEFT JOIN projects p ON d.dept_id = p.dept_id
ORDER BY d.dept_name, e.emp_name;

-- Exercise 8.2: Self Join
-- Add manager_id column
ALTER TABLE employees ADD COLUMN manager_id INT;

-- Update with sample data
UPDATE employees SET manager_id = 3 WHERE emp_id = 1;
UPDATE employees SET manager_id = 3 WHERE emp_id = 2;
UPDATE employees SET manager_id = NULL WHERE emp_id = 3;
UPDATE employees SET manager_id = 3 WHERE emp_id = 4;
UPDATE employees SET manager_id = 3 WHERE emp_id = 5;

-- Self join query
SELECT
    e.emp_name AS employee,
    m.emp_name AS manager
FROM employees e
LEFT JOIN employees m ON e.manager_id = m.emp_id;

-- Exercise 8.3: Join with Subquery
SELECT d.dept_name, AVG(e.salary) AS avg_salary
FROM departments d
INNER JOIN employees e ON d.dept_id = e.dept_id
GROUP BY d.dept_id, d.dept_name
HAVING AVG(e.salary) > 50000;



-- Lab Questions & Theoretical Answers

/*
1. What is the difference between INNER JOIN and LEFT JOIN?
   Answer: INNER JOIN returns only rows that have matching values in both tables. LEFT JOIN returns all rows from the left table, and the matched rows from the right table; if no match is found, NULL values are returned for columns of the right table.

2. When would you use CROSS JOIN in a practical scenario?
   Answer: CROSS JOIN is useful for generating all possible combinations of two datasets, such as creating matrix reports, scheduling matrices (e.g. assigning every employee to every project for evaluation), generating test data, or pairing product options (colors x sizes).

3. Explain why the position of a filter condition (ON vs WHERE) matters for outer joins but not for inner joins.
   Answer: In outer joins, putting a condition in the ON clause filters rows before joining, preserving outer table rows with NULLs for unmatched criteria. Putting it in the WHERE clause filters rows after joining, removing NULL rows and turning the outer join into an inner join. For inner joins, both clauses eliminate non-matching rows identically.

4. What is the result of: SELECT COUNT(*) FROM table1 CROSS JOIN table2 if table1 has 5 rows and table2 has 10 rows?
   Answer: The result is 50 (5 * 10 = 50 rows).

5. How does NATURAL JOIN determine which columns to join on?
   Answer: NATURAL JOIN automatically inspects table schemas and joins on all columns that share identical names in both tables.

6. Convert this LEFT JOIN to a RIGHT JOIN: SELECT * FROM A LEFT JOIN B ON A.id = B.id
   Answer: SELECT * FROM B RIGHT JOIN A ON A.id = B.id (or SELECT * FROM B RIGHT JOIN A ON B.id = A.id).

7. What are the potential risks of using NATURAL JOIN?
   Answer: NATURAL JOIN can break unexpectedly if columns with matching names are added to either table in schema migrations, altering join criteria silently and potentially returning incorrect results or zero rows.

8. When should you use FULL OUTER JOIN instead of other join types?
   Answer: Use FULL OUTER JOIN when you want to retain all records from both tables regardless of matches, allowing you to identify both unmatched left-side entities and unmatched right-side entities simultaneously (e.g. finding orphaned records or data reconciliation).
*/

