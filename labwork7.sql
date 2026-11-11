
-- PART 2: CREATING BASIC VIEWS

-- Exercise 2.1: Simple View Creation
CREATE VIEW employee_details AS
SELECT
    e.emp_name,
    e.salary,
    d.dept_name,
    d.location
FROM employees AS e
INNER JOIN departments AS d
    ON e.dept_id = d.dept_id;

-- Test:
SELECT * FROM employee_details;


-- Exercise 2.2: View with Aggregation
CREATE VIEW dept_statistics AS
SELECT
    d.dept_name,
    COUNT(e.emp_id) AS employee_count,
    AVG(e.salary) AS average_salary,
    MAX(e.salary) AS maximum_salary,
    MIN(e.salary) AS minimum_salary
FROM departments AS d
LEFT JOIN employees AS e
    ON d.dept_id = e.dept_id
GROUP BY d.dept_id, d.dept_name;

-- Test:
SELECT *
FROM dept_statistics
ORDER BY employee_count DESC;

-- Exercise 2.3: View with Multiple Joins
CREATE VIEW project_overview AS
SELECT
    p.project_name,
    p.budget,
    d.dept_name,
    d.location,
    COUNT(e.emp_id) AS team_size
FROM projects AS p
JOIN departments AS d
    ON p.dept_id = d.dept_id
LEFT JOIN employees AS e
    ON e.dept_id = d.dept_id
GROUP BY
    p.project_id,
    p.project_name,
    p.budget,
    d.dept_id,
    d.dept_name,
    d.location;

-- Exercise 2.4: View with Filtering
CREATE VIEW high_earners AS
SELECT
    e.emp_name,
    e.salary,
    d.dept_name
FROM employees AS e
JOIN departments AS d
    ON e.dept_id = d.dept_id
WHERE e.salary > 55000;

-- Test:
SELECT * FROM high_earners;

-- PART 3: MODIFYING AND MANAGING VIEWS

-- Exercise 3.1: Replace a View
CREATE OR REPLACE VIEW employee_details AS
SELECT
    e.emp_name,
    e.salary,
    d.dept_name,
    d.location,
    CASE
        WHEN e.salary > 60000 THEN 'High'
        WHEN e.salary > 50000 THEN 'Medium'
        ELSE 'Standard'
    END AS salary_grade
FROM employees AS e
INNER JOIN departments AS d
    ON e.dept_id = d.dept_id;

-- Exercise 3.2: Rename a View
ALTER VIEW high_earners RENAME TO top_performers;

-- Verify:
SELECT * FROM top_performers;

-- Exercise 3.3: Create and Drop a Temporary View
CREATE VIEW temp_view AS
SELECT *
FROM employees
WHERE salary < 50000;

DROP VIEW temp_view;

-- PART 4: UPDATABLE VIEWS

-- Exercise 4.1: Create an Updatable View
CREATE VIEW employee_salaries AS
SELECT emp_id, emp_name, dept_id, salary
FROM employees;

-- Exercise 4.2: Update Through a View
UPDATE employee_salaries
SET salary = 52000
WHERE emp_name = 'John Smith';

-- Verify:
SELECT * FROM employees
WHERE emp_name = 'John Smith';

-- The underlying employees table is updated because this is a simple
-- updatable view based directly on one table.

-- Exercise 4.3: Insert Through a View
INSERT INTO employee_salaries (emp_id, emp_name, dept_id, salary)
VALUES (6, 'Alice Johnson', 102, 58000);

-- Verify:
SELECT * FROM employees
WHERE emp_id = 6;

-- The insert is reflected in the underlying employees table.

-- Exercise 4.4: View with CHECK OPTION
CREATE VIEW it_employees AS
SELECT emp_id, emp_name, dept_id, salary
FROM employees
WHERE dept_id = 101
WITH LOCAL CHECK OPTION;


-- PART 5: MATERIALIZED VIEWS

-- Exercise 5.1: Create a Materialized View

CREATE MATERIALIZED VIEW dept_summary_mv AS
WITH employee_totals AS (
    SELECT
        dept_id,
        COUNT(*) AS total_employees,
        COALESCE(SUM(salary), 0) AS total_salaries
    FROM employees
    GROUP BY dept_id
),
project_totals AS (
    SELECT
        dept_id,
        COUNT(*) AS total_projects,
        COALESCE(SUM(budget), 0) AS total_project_budget
    FROM projects
    GROUP BY dept_id
)
SELECT
    d.dept_id,
    d.dept_name,
    COALESCE(e.total_employees, 0) AS total_employees,
    COALESCE(e.total_salaries, 0) AS total_salaries,
    COALESCE(p.total_projects, 0) AS total_projects,
    COALESCE(p.total_project_budget, 0) AS total_project_budget
FROM departments AS d
LEFT JOIN employee_totals AS e
    ON d.dept_id = e.dept_id
LEFT JOIN project_totals AS p
    ON d.dept_id = p.dept_id
WITH DATA;

-- Query:
SELECT *
FROM dept_summary_mv
ORDER BY total_employees DESC;

-- Exercise 5.2: Refresh Materialized View
INSERT INTO employees (emp_id, emp_name, dept_id, salary)
VALUES (8, 'Charlie Brown', 101, 54000);

-- Before refresh, the materialized view still contains its old snapshot:
SELECT * FROM dept_summary_mv
WHERE dept_id = 101;

-- Refresh and query again:
REFRESH MATERIALIZED VIEW dept_summary_mv;

SELECT * FROM dept_summary_mv
WHERE dept_id = 101;


-- Exercise 5.3: Concurrent Refresh
CREATE UNIQUE INDEX dept_summary_mv_dept_id_idx
ON dept_summary_mv (dept_id);

REFRESH MATERIALIZED VIEW CONCURRENTLY dept_summary_mv;

-- Exercise 5.4: Materialized View with NO DATA
CREATE MATERIALIZED VIEW project_stats_mv AS
SELECT
    p.project_name,
    p.budget,
    d.dept_name,
    COUNT(e.emp_id) AS assigned_employee_count
FROM projects AS p
JOIN departments AS d
    ON p.dept_id = d.dept_id
LEFT JOIN employees AS e
    ON e.dept_id = d.dept_id
GROUP BY
    p.project_id,
    p.project_name,
    p.budget,
    d.dept_id,
    d.dept_name
WITH NO DATA;

-- Expected-failure test (run separately before refreshing):
-- SELECT * FROM project_stats_mv;
-- Expected error: materialized view "project_stats_mv" has not been populated.
-- Fix:
REFRESH MATERIALIZED VIEW project_stats_mv;

SELECT * FROM project_stats_mv;

-- PART 6: DATABASE ROLES

-- Exercise 6.1: Create Basic Roles
CREATE ROLE analyst;
CREATE ROLE data_viewer LOGIN PASSWORD 'viewer123';
CREATE USER report_user WITH PASSWORD 'report456';

-- View roles:
SELECT rolname
FROM pg_roles
WHERE rolname NOT LIKE 'pg_%';

-- Exercise 6.2: Role with Specific Attributes
CREATE ROLE db_creator CREATEDB LOGIN PASSWORD 'creator789';
CREATE ROLE user_manager CREATEROLE LOGIN PASSWORD 'manager101';
CREATE ROLE admin_user SUPERUSER LOGIN PASSWORD 'admin999';

-- Exercise 6.3: Grant Privileges to Roles
GRANT SELECT ON employees, departments, projects TO analyst;
GRANT ALL PRIVILEGES ON employee_details TO data_viewer;
GRANT SELECT, INSERT ON employees TO report_user;

-- Exercise 6.4: Create Group Roles
CREATE ROLE hr_team;
CREATE ROLE finance_team;
CREATE ROLE it_team;

CREATE USER hr_user1 WITH PASSWORD 'hr001';
CREATE USER hr_user2 WITH PASSWORD 'hr002';
CREATE USER finance_user1 WITH PASSWORD 'fin001';

GRANT hr_team TO hr_user1;
GRANT hr_team TO hr_user2;
GRANT finance_team TO finance_user1;

GRANT SELECT, UPDATE ON employees TO hr_team;
GRANT SELECT ON dept_statistics TO finance_team;

-- Exercise 6.5: Revoke Privileges
REVOKE UPDATE ON employees FROM hr_team;
REVOKE hr_team FROM hr_user2;
REVOKE ALL PRIVILEGES ON employee_details FROM data_viewer;

-- Exercise 6.6: Modify Role Attributes
ALTER ROLE analyst LOGIN PASSWORD 'analyst123';
ALTER ROLE user_manager SUPERUSER;
ALTER ROLE analyst PASSWORD NULL;
ALTER ROLE data_viewer CONNECTION LIMIT 5;

-- PART 7: ADVANCED ROLE MANAGEMENT

-- Exercise 7.1: Role Hierarchies
CREATE ROLE read_only;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO read_only;

CREATE ROLE junior_analyst LOGIN PASSWORD 'junior123';
CREATE ROLE senior_analyst LOGIN PASSWORD 'senior123';

GRANT read_only TO junior_analyst;
GRANT read_only TO senior_analyst;

GRANT INSERT, UPDATE ON employees TO senior_analyst;

-- Exercise 7.2: Object Ownership
CREATE ROLE project_manager LOGIN PASSWORD 'pm123';

ALTER VIEW dept_statistics OWNER TO project_manager;
ALTER TABLE projects OWNER TO project_manager;

-- Check ownership:
SELECT tablename, tableowner
FROM pg_tables
WHERE schemaname = 'public';

-- Exercise 7.3: Reassign and Drop Roles
CREATE ROLE temp_owner LOGIN;

CREATE TABLE temp_table (
    id INT
);

ALTER TABLE temp_table OWNER TO temp_owner;

REASSIGN OWNED BY temp_owner TO postgres;
DROP OWNED BY temp_owner;
DROP ROLE temp_owner;

-- Exercise 7.4: Row-Level Security with Views
CREATE VIEW hr_employee_view AS
SELECT *
FROM employees
WHERE dept_id = 102;

GRANT SELECT ON hr_employee_view TO hr_team;

CREATE VIEW finance_employee_view AS
SELECT emp_id, emp_name, salary
FROM employees;

GRANT SELECT ON finance_employee_view TO finance_team;

-- PART 8: PRACTICAL SCENARIOS

-- Exercise 8.1: Department Dashboard View
CREATE VIEW dept_dashboard AS
WITH employee_stats AS (
    SELECT
        dept_id,
        COUNT(*) AS employee_count,
        AVG(salary) AS average_salary
    FROM employees
    GROUP BY dept_id
),
project_stats AS (
    SELECT
        dept_id,
        COUNT(*) AS active_project_count,
        COALESCE(SUM(budget), 0) AS total_project_budget
    FROM projects
    GROUP BY dept_id
)
SELECT
    d.dept_name,
    d.location,
    COALESCE(e.employee_count, 0) AS employee_count,
    ROUND(COALESCE(e.average_salary, 0)::numeric, 2) AS average_salary,
    COALESCE(p.active_project_count, 0) AS active_project_count,
    COALESCE(p.total_project_budget, 0) AS total_project_budget,
    ROUND(
        COALESCE(p.total_project_budget, 0)::numeric
        / NULLIF(COALESCE(e.employee_count, 0), 0),
        2
    ) AS budget_per_employee
FROM departments AS d
LEFT JOIN employee_stats AS e
    ON d.dept_id = e.dept_id
LEFT JOIN project_stats AS p
    ON d.dept_id = p.dept_id;

-- Exercise 8.2: Audit View
ALTER TABLE projects
ADD COLUMN created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP;

CREATE VIEW high_budget_projects AS
SELECT
    p.project_name,
    p.budget,
    d.dept_name,
    p.created_date,
    CASE
        WHEN p.budget > 150000 THEN 'Critical Review Required'
        WHEN p.budget > 100000 THEN 'Management Approval Needed'
        ELSE 'Standard Process'
    END AS approval_status
FROM projects AS p
JOIN departments AS d
    ON p.dept_id = d.dept_id
WHERE p.budget > 75000;

-- Exercise 8.3: Create Access Control System

-- Level 1: Viewer Role
CREATE ROLE viewer_role;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO viewer_role;

-- Level 2: Entry Role
CREATE ROLE entry_role;
GRANT viewer_role TO entry_role;
GRANT INSERT ON employees, projects TO entry_role;

-- Level 3: Analyst Role
CREATE ROLE analyst_role;
GRANT entry_role TO analyst_role;
GRANT UPDATE ON employees, projects TO analyst_role;

-- Level 4: Manager Role
CREATE ROLE manager_role;
GRANT analyst_role TO manager_role;
GRANT DELETE ON employees, projects TO manager_role;

-- Create users:
CREATE USER alice WITH PASSWORD 'alice123';
CREATE USER bob WITH PASSWORD 'bob123';
CREATE USER charlie WITH PASSWORD 'charlie123';

-- Assign users to their access levels:
GRANT viewer_role TO alice;
GRANT analyst_role TO bob;
GRANT manager_role TO charlie;

-- END OF LABORATORY WORK 7

