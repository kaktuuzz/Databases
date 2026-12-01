-- LABORATORY WORK 10: SQL TRANSACTIONS AND ISOLATION LEVELS

-- 3.1 SETUP
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS accounts CASCADE;

CREATE TABLE accounts (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    balance DECIMAL(10,2) DEFAULT 0.00
);
CREATE TABLE products (
    id SERIAL PRIMARY KEY,
    shop VARCHAR(100) NOT NULL,
    product VARCHAR(100) NOT NULL,
    price DECIMAL(10,2) NOT NULL
);

INSERT INTO accounts(name,balance) VALUES
('Alice',1000.00),('Bob',500.00),('Wally',750.00);
INSERT INTO products(shop,product,price) VALUES
('Joe''s Shop','Coke',2.50),('Joe''s Shop','Pepsi',3.00);

SELECT * FROM accounts ORDER BY id;
SELECT * FROM products ORDER BY id;

-- 3.2 TASK 1: BASIC TRANSACTION WITH COMMIT
BEGIN;
UPDATE accounts SET balance=balance-100.00 WHERE name='Alice';
UPDATE accounts SET balance=balance+100.00 WHERE name='Bob';
COMMIT;
SELECT name,balance FROM accounts WHERE name IN ('Alice','Bob') ORDER BY name;

-- Answers:
-- a) Alice = 900.00; Bob = 600.00.
-- b) COMMIT makes both updates permanent together; a pre-COMMIT failure rolls back both.
-- c) Without a transaction, the first update could commit before a crash, leaving a half-transfer.

-- 3.3 TASK 2: ROLLBACK
BEGIN;
UPDATE accounts SET balance=balance-500.00 WHERE name='Alice';
SELECT * FROM accounts WHERE name='Alice';
ROLLBACK;
SELECT * FROM accounts WHERE name='Alice';

-- Answers:
-- a) 400.00.
-- b) 900.00; ROLLBACK discards the uncommitted change.
-- c) On validation failure, bad input, or business-rule violations.

-- 3.4 TASK 3: SAVEPOINTS
BEGIN;
UPDATE accounts SET balance=balance-100.00 WHERE name='Alice';
SAVEPOINT my_savepoint;
UPDATE accounts SET balance=balance+100.00 WHERE name='Bob';
ROLLBACK TO SAVEPOINT my_savepoint;
UPDATE accounts SET balance=balance+100.00 WHERE name='Wally';
COMMIT;
SELECT name,balance FROM accounts
WHERE name IN ('Alice','Bob','Wally') ORDER BY name;

-- Answers:
-- a) Alice = 800.00, Bob = 600.00, Wally = 850.00.
-- b) Bob's credit was undone by rolling back to the savepoint, leaving his balance unchanged.
-- c) To undo only later steps while keeping earlier work in the transaction.

-- 3.5 TASK 4: ISOLATION LEVEL DEMONSTRATION (TWO SESSIONS)
-- Scenario A: READ COMMITTED
-- TERMINAL 1:
BEGIN TRANSACTION ISOLATION LEVEL READ COMMITTED;
SELECT * FROM products WHERE shop='Joe''s Shop' ORDER BY id;

-- TERMINAL 2:
BEGIN;
DELETE FROM products WHERE shop='Joe''s Shop';
INSERT INTO products(shop,product,price)
VALUES ('Joe''s Shop','Fanta',3.50);
COMMIT;

-- TERMINAL 1:
SELECT * FROM products WHERE shop='Joe''s Shop' ORDER BY id;
COMMIT;

-- Scenario B: SERIALIZABLE
DELETE FROM products WHERE shop='Joe''s Shop';
INSERT INTO products(shop,product,price)
VALUES ('Joe''s Shop','Coke',2.50),('Joe''s Shop','Pepsi',3.00);

-- TERMINAL 1:
BEGIN TRANSACTION ISOLATION LEVEL SERIALIZABLE;
SELECT * FROM products WHERE shop='Joe''s Shop' ORDER BY id;

-- TERMINAL 2:
BEGIN;
DELETE FROM products WHERE shop='Joe''s Shop';
INSERT INTO products(shop,product,price)
VALUES ('Joe''s Shop','Fanta',3.50);
COMMIT;

-- TERMINAL 1:
SELECT * FROM products WHERE shop='Joe''s Shop' ORDER BY id;
COMMIT;

-- Answers:
-- a) Coke and Pepsi first, then Fanta after Terminal 2 commits.
-- b) Still Coke and Pepsi under the transaction snapshot.
-- c) READ COMMITTED takes a snapshot per statement; SERIALIZABLE ensures serializability and may abort conflicts (40001).

-- 3.6 TASK 5: PHANTOM READ (TWO SESSIONS)
-- TERMINAL 1:
BEGIN TRANSACTION ISOLATION LEVEL REPEATABLE READ;
SELECT MAX(price),MIN(price) FROM products WHERE shop='Joe''s Shop';

-- TERMINAL 2:
BEGIN;
INSERT INTO products(shop,product,price)
VALUES ('Joe''s Shop','Sprite',4.00);
COMMIT;

-- TERMINAL 1:
SELECT MAX(price),MIN(price) FROM products WHERE shop='Joe''s Shop';
COMMIT;

-- Answers:
-- a) No, Sprite is outside the REPEATABLE READ snapshot.
-- b) A repeated condition query returns a different row set due to another transaction's insert, update, or delete.
-- c) SERIALIZABLE, and in PostgreSQL also REPEATABLE READ.

-- 3.7 TASK 6: DIRTY READ (TWO SESSIONS)
-- TERMINAL 1:
BEGIN TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
SELECT * FROM products WHERE shop='Joe''s Shop' ORDER BY id;

-- TERMINAL 2:
BEGIN;
UPDATE products SET price=99.99 WHERE product='Fanta';

-- TERMINAL 1:
SELECT * FROM products WHERE shop='Joe''s Shop' ORDER BY id;

-- TERMINAL 2:
ROLLBACK;

-- TERMINAL 1:
SELECT * FROM products WHERE shop='Joe''s Shop' ORDER BY id;
COMMIT;

-- Answers:
-- a) No, PostgreSQL maps READ UNCOMMITTED to READ COMMITTED.
-- b) Reading another transaction's uncommitted changes.
-- c) It risks acting on rolled-back data; PostgreSQL never allows dirty reads.

-- 4. INDEPENDENT EXERCISE 1: TRANSFER $200 IF FUNDS ARE SUFFICIENT
BEGIN;
DO $$
DECLARE
    v_balance NUMERIC(10,2);
BEGIN
    SELECT balance INTO v_balance
    FROM accounts WHERE name='Bob'
    FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Bob account does not exist';
    END IF;
    IF v_balance < 200.00 THEN
        RAISE EXCEPTION 'Insufficient funds: Bob has %, needs 200.00',v_balance;
    END IF;
    UPDATE accounts SET balance=balance-200.00 WHERE name='Bob';
    UPDATE accounts SET balance=balance+200.00 WHERE name='Wally';
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Wally account does not exist';
    END IF;
END;
$$;
COMMIT;
SELECT name,balance FROM accounts
WHERE name IN ('Bob','Wally') ORDER BY name;

-- 4. INDEPENDENT EXERCISE 2: MULTIPLE SAVEPOINTS
BEGIN;
INSERT INTO products(shop,product,price)
VALUES ('Training Shop','Test Product',10.00);
SAVEPOINT after_insert;
UPDATE products SET price=12.00
WHERE shop='Training Shop' AND product='Test Product';
SAVEPOINT after_update;
DELETE FROM products
WHERE shop='Training Shop' AND product='Test Product';
ROLLBACK TO SAVEPOINT after_insert;
COMMIT;
SELECT * FROM products
WHERE shop='Training Shop' AND product='Test Product';

-- 4. INDEPENDENT EXERCISE 3: CONCURRENT WITHDRAWALS
CREATE TABLE IF NOT EXISTS withdrawal_demo (
    account_id INT PRIMARY KEY,
    balance NUMERIC(10,2) NOT NULL CHECK(balance>=0)
);
INSERT INTO withdrawal_demo VALUES (1,300.00)
ON CONFLICT(account_id) DO UPDATE SET balance=EXCLUDED.balance;

-- Method A: READ COMMITTED with row locking
-- TERMINAL 1:
BEGIN TRANSACTION ISOLATION LEVEL READ COMMITTED;
SELECT balance FROM withdrawal_demo WHERE account_id=1 FOR UPDATE;
UPDATE withdrawal_demo SET balance=balance-200 WHERE account_id=1;
COMMIT;

-- TERMINAL 2:
BEGIN TRANSACTION ISOLATION LEVEL READ COMMITTED;
SELECT balance FROM withdrawal_demo WHERE account_id=1 FOR UPDATE;
ROLLBACK;

-- Method B: SERIALIZABLE
UPDATE withdrawal_demo SET balance=300 WHERE account_id=1;

-- TERMINAL 1 & TERMINAL 2:
BEGIN TRANSACTION ISOLATION LEVEL SERIALIZABLE;
SELECT balance FROM withdrawal_demo WHERE account_id=1;
UPDATE withdrawal_demo SET balance=balance-200
WHERE account_id=1 AND balance>=200;
COMMIT;

-- 4. INDEPENDENT EXERCISE 4: SELLS(shop, product, price), MAX < MIN
DROP TABLE IF EXISTS sells;
CREATE TABLE sells (
    shop VARCHAR(100) NOT NULL,
    product VARCHAR(100) NOT NULL,
    price NUMERIC(10,2) NOT NULL,
    PRIMARY KEY(shop,product)
);
INSERT INTO sells VALUES
('Shop A','Product A',10.00),('Shop A','Product B',20.00);
SELECT * FROM sells ORDER BY product;

-- WITHOUT A TRANSACTION
-- TERMINAL 1:
SELECT MAX(price) FROM sells WHERE shop='Shop A';

-- TERMINAL 2:
UPDATE sells SET price=30.00
WHERE shop='Shop A' AND product='Product A';
UPDATE sells SET price=40.00
WHERE shop='Shop A' AND product='Product B';

-- TERMINAL 1:
SELECT MIN(price) FROM sells WHERE shop='Shop A';

-- WITH A TRANSACTION
UPDATE sells SET price=10 WHERE shop='Shop A' AND product='Product A';
UPDATE sells SET price=20 WHERE shop='Shop A' AND product='Product B';

-- TERMINAL 1:
BEGIN TRANSACTION ISOLATION LEVEL REPEATABLE READ;
SELECT MAX(price) FROM sells WHERE shop='Shop A';

-- TERMINAL 2:
UPDATE sells SET price=30
WHERE shop='Shop A' AND product='Product A';
UPDATE sells SET price=40
WHERE shop='Shop A' AND product='Product B';
COMMIT;

-- TERMINAL 1:
SELECT MIN(price) FROM sells WHERE shop='Shop A';
COMMIT;

-- 5. QUESTIONS FOR SELF-ASSESSMENT
-- 1. ACID:
--    Atomicity: all or nothing.
--    Consistency: constraints stay valid.
--    Isolation: concurrent transactions stay isolated.
--    Durability: committed changes survive crashes.
--
-- 2. COMMIT saves changes; ROLLBACK discards uncommitted changes.
--
-- 3. To undo only a later part of a transaction while keeping earlier steps.
--
-- 4. Isolation levels:
--    READ UNCOMMITTED: acts as READ COMMITTED in PostgreSQL.
--    READ COMMITTED: new snapshot per statement.
--    REPEATABLE READ: single transaction snapshot; no phantoms in PostgreSQL.
--    SERIALIZABLE: serial execution equivalent; may require retry (40001).
--
-- 5. Reading uncommitted data from another transaction (disallowed in PostgreSQL).
--
-- 6. Re-reading the same row returns changed data after another commit.
--
-- 7. A condition query returns a different row set due to another transaction.
--
-- 8. READ COMMITTED gives higher concurrency and fewer retries under heavy load.
--
-- 9. They group operations, protect consistency, and coordinate concurrency.
--
-- 10. Incomplete transactions are rolled back during crash recovery.

-- 6. CONCLUSION
-- Covered transaction control (BEGIN, COMMIT, ROLLBACK, SAVEPOINT) and PostgreSQL isolation levels.
