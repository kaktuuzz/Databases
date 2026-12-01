
-- PART 1. DATABASE SETUP

DROP TABLE IF EXISTS rentals, bikes, members, stations CASCADE;

CREATE TABLE stations (
    station_id   INT PRIMARY KEY,
    station_name VARCHAR(50) NOT NULL,
    city         VARCHAR(40) NOT NULL,
    capacity     INT NOT NULL
);

CREATE TABLE bikes (
    bike_id    INT PRIMARY KEY,
    model      VARCHAR(50) NOT NULL,
    station_id INT REFERENCES stations(station_id),
    daily_rate NUMERIC(8,2) NOT NULL
);

CREATE TABLE members (
    member_id INT PRIMARY KEY,
    full_name VARCHAR(60) NOT NULL,
    city      VARCHAR(40) NOT NULL,
    joined_on DATE NOT NULL
);

CREATE TABLE rentals (
    rental_id  INT PRIMARY KEY,
    member_id  INT REFERENCES members(member_id),
    bike_id    INT REFERENCES bikes(bike_id),
    start_date DATE NOT NULL,
    end_date   DATE,
    fee        NUMERIC(8,2)
);

INSERT INTO stations VALUES
    (10, 'Central Park', 'Almaty',   4),
    (20, 'Riverside',    'Almaty',   3),
    (30, 'Expo Gate',    'Astana',   5),
    (40, 'Old Town',     'Shymkent', 2),
    (50, 'Depot',        'Astana',   0);

INSERT INTO bikes VALUES
    (101, 'City Cruiser', 10, 4.50),
    (102, 'City Cruiser', 10, 4.50),
    (103, 'Mountain X',   20, 7.00),
    (104, 'Mountain X',   30, 7.00),
    (105, 'Road Sprint',  30, 9.25),
    (106, 'Folding Mini', 40, 3.75),
    (107, 'Cargo Hauler', 20, 12.00),
    (108, 'Road Sprint',  10, 9.25);

INSERT INTO members VALUES
    (1, 'Aisha Nurlanova', 'Almaty',   DATE '2023-03-14'),
    (2, 'Daniyar Serik',   'Almaty',   DATE '2023-07-02'),
    (3, 'Marta Kowalski',  'Astana',   DATE '2024-01-20'),
    (4, 'Chen Wei',        'Astana',   DATE '2024-05-11'),
    (5, 'Omar Haddad',     'Shymkent', DATE '2024-09-30'),
    (6, 'Elena Petrova',   'Almaty',   DATE '2025-02-05');

INSERT INTO rentals VALUES
    ( 1, 1, 101, DATE '2024-04-05', DATE '2024-04-08', 13.50),
    ( 2, 1, 103, DATE '2024-06-11', DATE '2024-06-16', 35.00),
    ( 3, 1, 108, DATE '2025-02-02', DATE '2025-02-04', 18.50),
    ( 4, 1, 102, DATE '2025-05-20', DATE '2025-05-27', 31.50),
    ( 5, 2, 101, DATE '2024-05-01', DATE '2024-05-02', 4.50),
    ( 6, 2, 107, DATE '2024-11-15', DATE '2024-11-19', 48.00),
    ( 7, 2, 107, DATE '2025-03-08', DATE '2025-03-14', 72.00),
    ( 8, 3, 104, DATE '2024-02-14', DATE '2024-02-18', 28.00),
    ( 9, 3, 105, DATE '2024-08-03', DATE '2024-08-06', 27.75),
    (10, 3, 104, DATE '2025-01-09', DATE '2025-01-10', 7.00),
    (11, 3, 105, DATE '2025-06-01', DATE '2025-06-09', 74.00),
    (12, 4, 104, DATE '2024-07-19', DATE '2024-07-21', 14.00),
    (13, 4, 105, DATE '2025-04-12', DATE '2025-04-15', 27.75),
    (14, 4, 103, DATE '2025-07-23', DATE '2025-07-29', 42.00),
    (15, 5, 106, DATE '2024-10-05', DATE '2024-10-12', 26.25),
    (16, 5, 106, DATE '2025-01-18', DATE '2025-01-20', 7.50),
    (17, 5, 106, DATE '2025-08-14', DATE '2025-08-21', 26.25),
    (18, 2, 102, DATE '2025-09-02', DATE '2025-09-05', 13.50),
    (19, 1, 101, DATE '2025-10-10', NULL,              NULL),
    (20, 4, 108, DATE '2024-12-28', DATE '2025-01-03', 55.50),
    (21, 3, 103, DATE '2025-02-26', DATE '2025-03-02', 28.00),
    (22, 5, 104, DATE '2025-05-05', DATE '2025-05-08', 21.00);

SELECT
    (SELECT COUNT(*) FROM stations) AS stations,
    (SELECT COUNT(*) FROM bikes) AS bikes,
    (SELECT COUNT(*) FROM members) AS members,
    (SELECT COUNT(*) FROM rentals) AS rentals;



-- PART 2. YOUR FIRST FUNCTION


-- Exercise 2.1: Number of days for one rental.
CREATE OR REPLACE FUNCTION rental_days(p_rental_id INT)
RETURNS INT
AS $$
DECLARE
    v_days INT;
BEGIN
    SELECT r.end_date - r.start_date
    INTO v_days
    FROM rentals AS r
    WHERE r.rental_id = p_rental_id;

    RETURN v_days;
END;
$$ LANGUAGE plpgsql;

SELECT rental_days(2);   
SELECT rental_days(11);  
SELECT rental_days(999); 

-- Answer 2.1:
-- Rental 19 returns NULL because its end_date is NULL, so date subtraction is NULL.
-- Rental 999 returns NULL because SELECT INTO found no row. The resulting NULLs
-- look the same to the caller, but their causes are different.

-- Exercise 2.2: Count all rentals of a member.
CREATE OR REPLACE FUNCTION member_rental_count(p_member_id INT)
RETURNS INT
AS $$
DECLARE
    v_count INT;
BEGIN
    SELECT COUNT(*)
    INTO v_count
    FROM rentals AS r
    WHERE r.member_id = p_member_id;

    RETURN v_count;
END;
$$ LANGUAGE plpgsql;

SELECT member_rental_count(1); -- 5
SELECT member_rental_count(5); -- 3
SELECT member_rental_count(6); -- 0

-- Answer 2.2:
-- COUNT(*) is an aggregate. It always returns one row and returns 0 when no
-- rows match. It does not return NULL for an empty input set. Members 6 and 99
-- both have zero matching rental rows, so both calls return 0.

-- Exercise 2.3: Return a station's city.
CREATE OR REPLACE FUNCTION station_city(p_station_id INT)
RETURNS VARCHAR
AS $$
DECLARE
    v_city VARCHAR(40);
BEGIN
    SELECT s.city
    INTO v_city
    FROM stations AS s
    WHERE s.station_id = p_station_id;

    RETURN v_city;
END;
$$ LANGUAGE plpgsql;

SELECT station_city(30); -- Astana
SELECT station_city(77); -- NULL: station does not exist

-- Exercise 2.4: Use rental_days() in a query.
SELECT
    r.rental_id,
    r.member_id,
    rental_days(r.rental_id) AS duration_days
FROM rentals AS r
WHERE rental_days(r.rental_id) > 4
ORDER BY duration_days DESC;


-- PART 3. PARAMETER MODES

-- Exercise 3.1: IN parameters (IN is the default mode).
CREATE OR REPLACE FUNCTION fee_with_discount(
    p_fee NUMERIC,
    p_percent NUMERIC
)
RETURNS NUMERIC
AS $$
BEGIN
    RETURN ROUND(p_fee * (1 - p_percent / 100), 2);
END;
$$ LANGUAGE plpgsql;

SELECT fee_with_discount(74.00, 15); -- 62.90

-- Exercise 3.2: One IN parameter and three OUT parameters.
CREATE OR REPLACE FUNCTION member_stats(
    p_member_id INT,
    OUT rental_cnt INT,
    OUT total_fee NUMERIC,
    OUT last_start DATE
)
AS $$
BEGIN
    SELECT
        COUNT(*)::INT,
        COALESCE(SUM(r.fee), 0),
        MAX(r.start_date)
    INTO rental_cnt, total_fee, last_start
    FROM rentals AS r
    WHERE r.member_id = p_member_id;
END;
$$ LANGUAGE plpgsql;

SELECT member_stats(3);
SELECT * FROM member_stats(3);
SELECT * FROM member_stats(6);

-- Answer 3.2:
-- SELECT member_stats(3) displays one composite value in one column.
-- SELECT * FROM member_stats(3) expands that composite value into three columns.
-- The second form is more convenient in a larger query because the outputs are
-- available as separate columns. For member 6: rental_cnt = 0, total_fee = 0,
-- last_start = NULL.

-- Exercise 3.3: INOUT parameter.
CREATE OR REPLACE FUNCTION apply_late_fee(INOUT p_fee NUMERIC)
AS $$
BEGIN
    p_fee := p_fee + 5.00;
END;
$$ LANGUAGE plpgsql;

SELECT apply_late_fee(fee)
FROM rentals
WHERE rental_id = 1; -- 18.50

-- Answer 3.3:
-- An INOUT parameter is both input and output. PostgreSQL returns its final
-- value automatically, so a RETURNS clause and explicit RETURN are unnecessary.

-- Exercise 3.4: VARIADIC input and three OUT values.
CREATE OR REPLACE FUNCTION fee_summary(
    VARIADIC p_fees NUMERIC[],
    OUT total NUMERIC,
    OUT average NUMERIC,
    OUT largest NUMERIC
)
AS $$
BEGIN
    SELECT
        SUM(p_fees[g.i]),
        ROUND(AVG(p_fees[g.i]), 2),
        MAX(p_fees[g.i])
    INTO total, average, largest
    FROM generate_subscripts(p_fees, 1) AS g(i);
END;
$$ LANGUAGE plpgsql;

SELECT * FROM fee_summary(13.50, 35.00, 18.50, 31.50);
SELECT * FROM fee_summary();


-- PART 4. DEFAULT VALUES AND FUNCTION OVERLOADING


-- Exercise 4.1: Sum all fees for one member.
CREATE OR REPLACE FUNCTION total_fees(p_member_id INT)
RETURNS NUMERIC
AS $$
DECLARE
    v_total NUMERIC;
BEGIN
    SELECT COALESCE(SUM(r.fee), 0)
    INTO v_total
    FROM rentals AS r
    WHERE r.member_id = p_member_id;

    RETURN v_total;
END;
$$ LANGUAGE plpgsql;

SELECT total_fees(1); 
SELECT total_fees(6); 


CREATE OR REPLACE FUNCTION total_fees(
    p_member_id INT,
    p_from_date DATE
)
RETURNS NUMERIC
AS $$
DECLARE
    v_total NUMERIC;
BEGIN
    SELECT COALESCE(SUM(r.fee), 0)
    INTO v_total
    FROM rentals AS r
    WHERE r.member_id = p_member_id
      AND r.start_date >= p_from_date;

    RETURN v_total;
END;
$$ LANGUAGE plpgsql;

SELECT total_fees(1, DATE '2024-01-01'); 
SELECT total_fees(1, DATE '2025-01-01'); 


SELECT
    p.proname,
    pg_get_function_identity_arguments(p.oid) AS argument_types
FROM pg_proc AS p
JOIN pg_namespace AS n ON n.oid = p.pronamespace
WHERE p.proname = 'total_fees'
  AND n.nspname = current_schema()

ORDER BY argument_types;

CREATE OR REPLACE FUNCTION total_fees(
    p_member_id INT,
    p_from_date DATE DEFAULT DATE '2025-01-01'
)
RETURNS NUMERIC
AS $$
DECLARE
    v_total NUMERIC;
BEGIN
    SELECT COALESCE(SUM(r.fee), 0)
    INTO v_total
    FROM rentals AS r
    WHERE r.member_id = p_member_id
      AND r.start_date >= p_from_date;

    RETURN v_total;
END;
$$ LANGUAGE plpgsql;


--
-- Answer 4.3:
-- PostgreSQL sees two candidates for one integer argument: total_fees(INT)
-- and total_fees(INT, DATE), where the second argument has a default. Neither
-- candidate is preferred, so resolution is ambiguous.

-- Exercise 4.4: Drop the one-argument overload by its full signature.
DROP FUNCTION total_fees(INT);

SELECT total_fees(1); -- 50.00; calls total_fees(INT, DATE DEFAULT '2025-01-01')

-- Answer 4.4:
-- The remaining two-parameter function answers the one-argument call and uses
-- its default date 2025-01-01, returning 50.00 for member 1.
-- Dropping the two-parameter version instead would leave total_fees(INT),
-- which would return 98.50. Therefore the answer would not be the same.

-- Exercise 4.5: Overload by argument type (member name).
CREATE OR REPLACE FUNCTION total_fees(p_member_name VARCHAR)
RETURNS NUMERIC
AS $$
DECLARE
    v_total NUMERIC;
BEGIN
    SELECT COALESCE(SUM(r.fee), 0)
    INTO v_total
    FROM members AS m
    LEFT JOIN rentals AS r ON r.member_id = m.member_id
    WHERE m.full_name = p_member_name;

    RETURN v_total;
END;
$$ LANGUAGE plpgsql;

SELECT total_fees('Aisha Nurlanova'); 
SELECT total_fees(1);                 

-- Answer 4.5:
-- The string literal resolves to total_fees(VARCHAR), while integer 1 resolves
-- to total_fees(INT, DATE DEFAULT ...). The VARCHAR overload does not accept an
-- integer argument, so it does not create ambiguity for total_fees(1).
-- The name version sums all recorded fees (98.50); the id version uses the
-- default cut-off date 2025-01-01 and sums only later rentals (50.00).


-- PART 5. FUNCTIONS THAT RETURN A TABLE

-- Exercise 5.1: Case-insensitive bike model search.
CREATE OR REPLACE FUNCTION find_bikes(p_pattern VARCHAR)
RETURNS TABLE (
    found_id INT,
    found_model VARCHAR,
    found_rate NUMERIC
)
AS $$
BEGIN
    RETURN QUERY
    SELECT b.bike_id, b.model, b.daily_rate
    FROM bikes AS b
    WHERE b.model ILIKE p_pattern
    ORDER BY b.bike_id;
END;
$$ LANGUAGE plpgsql;

SELECT * FROM find_bikes('%road%');
SELECT * FROM find_bikes('%Mini');

-- Exercise 5.2: Member rental history with joins.
CREATE OR REPLACE FUNCTION member_history(p_member_id INT)
RETURNS TABLE (
    rental_id INT,
    bike_model VARCHAR,
    station_name VARCHAR,
    duration_days INT,
    rental_fee NUMERIC
)
AS $$
BEGIN
    RETURN QUERY
    SELECT
        r.rental_id,
        b.model,
        s.station_name,
        COALESCE(r.end_date, CURRENT_DATE) - r.start_date,
        r.fee
    FROM rentals AS r
    JOIN bikes AS b ON b.bike_id = r.bike_id
    LEFT JOIN stations AS s ON s.station_id = b.station_id
    WHERE r.member_id = p_member_id
    ORDER BY r.start_date;
END;
$$ LANGUAGE plpgsql;

SELECT * FROM member_history(3);


-- Fix 1: rename the output columns so they do not collide.
CREATE OR REPLACE FUNCTION bike_list(p_station_id INT)
RETURNS TABLE (found_bike_id INT, found_model VARCHAR)
AS $$
BEGIN
    RETURN QUERY
    SELECT b.bike_id, b.model
    FROM bikes AS b
    WHERE b.station_id = p_station_id
    ORDER BY b.bike_id;
END;
$$ LANGUAGE plpgsql;

SELECT * FROM bike_list(10);

DROP FUNCTION bike_list(INT);

CREATE OR REPLACE FUNCTION bike_list(p_station_id INT)
RETURNS TABLE (bike_id INT, model VARCHAR)
AS $$
BEGIN
    RETURN QUERY
    SELECT b.bike_id, b.model
    FROM bikes AS b
    WHERE b.station_id = p_station_id
    ORDER BY b.bike_id;
END;
$$ LANGUAGE plpgsql;

SELECT * FROM bike_list(10);


CREATE OR REPLACE FUNCTION station_board(p_city VARCHAR)
RETURNS TABLE (
    s_name VARCHAR,
    s_bikes INT,
    s_free INT
)
AS $$
BEGIN
    RETURN QUERY
    SELECT
        s.station_name,
        COUNT(b.bike_id)::INT,
        (s.capacity - COUNT(b.bike_id))::INT
    FROM stations AS s
    LEFT JOIN bikes AS b ON b.station_id = s.station_id
    WHERE s.city = p_city
    GROUP BY s.station_id, s.station_name, s.capacity
    ORDER BY s.station_id;
END;
$$ LANGUAGE plpgsql;

SELECT * FROM station_board('Almaty');
SELECT * FROM station_board('Astana');

-- PART 6. BLOCK STRUCTURE, DO BLOCKS AND SUBBLOCKS

-- Exercise 6.1: A labelled anonymous block.
DO $$
<<rental_report>>
DECLARE
    total_rentals INT := 0;
BEGIN
    SELECT COUNT(*)::INT
    INTO total_rentals
    FROM rentals;

    RAISE NOTICE 'The rentals table holds % rows.', total_rentals;
END rental_report;
$$;

-- Exercise 6.2: A subblock shadows the outer variable.
DO $$
<<outer_block>>
DECLARE
    fee_total NUMERIC;
BEGIN
    SELECT COALESCE(SUM(r.fee), 0)
    INTO fee_total
    FROM rentals AS r;

    RAISE NOTICE '1. Outer value before subblock: %', fee_total;

    DECLARE
        fee_total NUMERIC;
    BEGIN
        SELECT COALESCE(SUM(r.fee), 0)
        INTO fee_total
        FROM rentals AS r
        WHERE r.start_date >= DATE '2025-01-01';

        RAISE NOTICE '2. Subblock value: %', fee_total;
        RAISE NOTICE '3. Outer value from subblock: %', outer_block.fee_total;
    END;

    RAISE NOTICE '4. Outer value after subblock: %', fee_total;
END outer_block;
$$;

DO $$
DECLARE
    shared_value NUMERIC := 123;
BEGIN
    DECLARE
    BEGIN
        RAISE NOTICE 'First subblock sees: %', shared_value;
    END;

    DECLARE
    BEGIN
        RAISE NOTICE 'Second subblock sees: %', shared_value;
    END;
END;
$$;

-- Exercise 6.4: Return fees before and from a date onwards.
CREATE OR REPLACE FUNCTION fee_split(
    p_from_date DATE,
    OUT before_total NUMERIC,
    OUT after_total NUMERIC
)
AS $$
BEGIN
    SELECT
        COALESCE(SUM(r.fee) FILTER (WHERE r.start_date < p_from_date), 0),
        COALESCE(SUM(r.fee) FILTER (WHERE r.start_date >= p_from_date), 0)
    INTO before_total, after_total
    FROM rentals AS r;
END;
$$ LANGUAGE plpgsql;

SELECT * FROM fee_split(DATE '2025-01-01');
SELECT
    before_total,
    after_total,
    before_total + after_total AS combined_total,
    (SELECT SUM(fee) FROM rentals) AS whole_table_total
FROM fee_split(DATE '2025-01-01');


-- PART 7. PRACTICAL SCENARIOS

-- Exercise 7.1: Bike count and station capacity percentage.
CREATE OR REPLACE FUNCTION station_load(
    p_station_id INT,
    OUT bikes_parked INT,
    OUT capacity_pct NUMERIC
)
AS $$
DECLARE
    v_capacity INT;
BEGIN
    SELECT s.capacity
    INTO v_capacity
    FROM stations AS s
    WHERE s.station_id = p_station_id;

    SELECT COUNT(*)::INT
    INTO bikes_parked
    FROM bikes AS b
    WHERE b.station_id = p_station_id;

    IF v_capacity IS NULL THEN
        capacity_pct := NULL;
    ELSIF v_capacity = 0 THEN
        capacity_pct := 0;
    ELSE
        capacity_pct := ROUND(bikes_parked::NUMERIC * 100 / v_capacity, 1);
    END IF;
END;
$$ LANGUAGE plpgsql;

SELECT s.station_id, s.station_name, l.*
FROM stations AS s,
LATERAL station_load(s.station_id) AS l
ORDER BY s.station_id;

-- Answer 7.1:
-- For a station with capacity 0, return 0.0% as a safe sentinel value meaning
-- no capacity is available for occupancy calculation. This avoids division by
-- zero. An alternative design could return NULL to mean "not applicable".

-- Exercise 7.2: Top members by total amount spent, default limit 3.
CREATE OR REPLACE FUNCTION top_members(p_limit INT DEFAULT 3)
RETURNS TABLE (
    member_name VARCHAR,
    rentals_count BIGINT,
    total_spent NUMERIC
)
AS $$
BEGIN
    RETURN QUERY
    SELECT
        m.full_name,
        COUNT(r.rental_id),
        COALESCE(SUM(r.fee), 0)
    FROM members AS m
    LEFT JOIN rentals AS r ON r.member_id = m.member_id
    GROUP BY m.member_id, m.full_name
    ORDER BY COALESCE(SUM(r.fee), 0) DESC, m.full_name
    LIMIT GREATEST(p_limit, 0);
END;
$$ LANGUAGE plpgsql;

SELECT * FROM top_members();
SELECT * FROM top_members(6);

-- Answer 7.2:
-- Aisha has 5 rentals, but Chen has only 4 and is ranked above her because
-- Chen's total fees are higher. The ranking is by total amount spent, not by
-- number of rentals.

-- Exercise 7.3: Invoice for a closed or open rental.
CREATE OR REPLACE FUNCTION rental_invoice(p_rental_id INT)
RETURNS TABLE (
    member_name VARCHAR,
    bike_model VARCHAR,
    days_count INT,
    amount_owed NUMERIC,
    rental_status VARCHAR
)
AS $$
BEGIN
    RETURN QUERY
    SELECT
        m.full_name,
        b.model,
        (COALESCE(r.end_date, CURRENT_DATE) - r.start_date)::INT,
        ROUND(
            (COALESCE(r.end_date, CURRENT_DATE) - r.start_date)::NUMERIC
            * b.daily_rate,
            2
        ),
        CASE
            WHEN r.end_date IS NULL THEN 'OPEN'::VARCHAR
            ELSE 'CLOSED'::VARCHAR
        END
    FROM rentals AS r
    JOIN members AS m ON m.member_id = r.member_id
    JOIN bikes AS b ON b.bike_id = r.bike_id
    WHERE r.rental_id = p_rental_id;
END;
$$ LANGUAGE plpgsql;

SELECT * FROM rental_invoice(11);
SELECT * FROM rental_invoice(19);

-- Answer 7.3:
-- Rental 11 lasted 8 days; 8 * 9.25 = 74.00, which equals the stored fee.
-- Rental 19 is open, so its duration is calculated up to CURRENT_DATE and
-- increases as calendar days pass. A function depending on CURRENT_DATE must
-- not be declared IMMUTABLE; its result can change without its arguments
-- changing. It should be VOLATILE (the default).

-- Exercise 7.4: City report, first version.
CREATE OR REPLACE FUNCTION city_report(p_city VARCHAR)
RETURNS TABLE (
    members_count BIGINT,
    rentals_count BIGINT,
    total_revenue NUMERIC
)
AS $$
BEGIN
    RETURN QUERY
    SELECT
        COUNT(DISTINCT m.member_id),
        COUNT(r.rental_id),
        COALESCE(SUM(r.fee), 0)
    FROM members AS m
    LEFT JOIN rentals AS r ON r.member_id = m.member_id
    WHERE m.city = p_city;
END;
$$ LANGUAGE plpgsql;

SELECT * FROM city_report('Almaty');
SELECT * FROM city_report('Astana');

-- Exercise 7.4: Overloaded version with a start-date filter.
CREATE OR REPLACE FUNCTION city_report(
    p_city VARCHAR,
    p_from_date DATE
)
RETURNS TABLE (
    members_count BIGINT,
    rentals_count BIGINT,
    total_revenue NUMERIC
)
AS $$
BEGIN
    RETURN QUERY
    SELECT
        COUNT(DISTINCT m.member_id),
        COUNT(r.rental_id),
        COALESCE(SUM(r.fee), 0)
    FROM members AS m
    LEFT JOIN rentals AS r
        ON r.member_id = m.member_id
       AND r.start_date >= p_from_date
    WHERE m.city = p_city;
END;
$$ LANGUAGE plpgsql;

SELECT * FROM city_report('Almaty', DATE '2025-01-01');

-- Demonstration of the WRONG placement of the date condition:
SELECT
    COUNT(DISTINCT m.member_id) AS members_count,
    COUNT(r.rental_id) AS rentals_count,
    COALESCE(SUM(r.fee), 0) AS total_revenue
FROM members AS m
LEFT JOIN rentals AS r ON r.member_id = m.member_id
WHERE m.city = 'Almaty'
  AND r.start_date >= DATE '2025-01-01';


-- LAB QUESTIONS

-- 1. A function name is only its identifier (for example, total_fees).
--    Its signature includes the name and input argument types. DROP FUNCTION
--    needs the signature because overloaded functions can share one name.

-- 2. Dollar quoting ($$ ... $$) marks the function body without requiring
--    embedded single quotes to be doubled. Example:
--    CREATE FUNCTION greeting() RETURNS TEXT AS $$
--    BEGIN
--        RETURN 'It's a bike!';
--    END;
--    $$ LANGUAGE plpgsql;
--    Without dollar quoting, the apostrophe inside the string would make
--    ordinary SQL string quoting awkward.

-- 3. OUT parameters are convenient for a fixed set of scalar outputs from a
--    calculation. RETURNS TABLE is better when the function returns multiple
--    rows with named columns and is queried like a table.

-- 4. VARIADIC consumes all remaining arguments into one array. If it were not
--    last, a call such as f(10, 20, 30) could not tell which values belong to
--    the variable-length list and which belong to the parameter after it.

-- 5. RETURN ends a scalar/composite function call with one result.
--    RETURN QUERY appends all rows from a query to a set/table-returning
--    function's result; execution can continue after RETURN QUERY.

-- 6. A DEFAULT parameter lets a function with more declared parameters accept
--    fewer arguments. That can overlap with an existing overload of shorter
--    arity, making an old call ambiguous. Avoid this by checking overloads
--    before deployment, using distinct function names/signatures, or removing
--    the conflicting overload in a controlled migration.

-- 7. A subblock variable exists only inside that subblock and cannot be read
--    after it ends or from sibling subblocks. A shadowed outer variable can be
--    accessed by qualifying it with the outer block label, e.g. outer_block.x.

-- 8. Advantage: one centrally defined business rule is reused consistently
--    by every client and can reduce network round trips. Disadvantage: database
--    logic is more database-specific and can be harder to version, test and scale.

-- 9. PL/pgSQL is trusted: ordinary users with the necessary database
--    privileges can create functions in it, and it cannot freely access
--    resources outside the database server. PL/Python is untrusted and can
--    access external resources; creating functions in it requires superuser
--    privileges and the language must be installed.

-- 10. CREATE OR REPLACE FUNCTION does not change an existing function's
--     argument types/signature. A different argument-type list creates a
--     separate overload. This can leave both functions in the database and
--     cause unexpected overload resolution or ambiguous calls.

