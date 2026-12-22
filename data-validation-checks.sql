-- ============================================================
-- SQL for QA: Data Validation Checks
-- Author: Sohaib bin Naseer
--
-- As a manual QA tester, the UI can look correct while the data
-- underneath is wrong. These are the checks I run directly on
-- the database to verify what the front end claims.
--
-- The demo tables below deliberately have NO constraints and
-- contain a few bad rows, simulating real production data that
-- slipped past validation. Every check query is written so that
-- "zero rows returned" means PASS and any row returned is a bug
-- report waiting to be filed.
--
-- How to run:
--   SQLite : sqlite3 qa-checks.db < data-validation-checks.sql
--   MySQL  : mysql -u root -p < data-validation-checks.sql
-- ============================================================

-- ---------- Demo data (intentionally imperfect) ----------

CREATE TABLE app_users (
    user_id   INTEGER,
    full_name VARCHAR(100),
    email     VARCHAR(150),
    age       INTEGER
);

CREATE TABLE orders (
    order_id   INTEGER,
    user_id    INTEGER,
    product    VARCHAR(100),
    quantity   INTEGER,
    unit_price DECIMAL(10, 2),
    status     VARCHAR(30)
);

INSERT INTO app_users (user_id, full_name, email, age) VALUES
    (1, 'Ahmed Raza',    'ahmed@example.com',  24),
    (2, 'Fatima Noor',   'fatima@example.com', 22),
    (3, 'Bilal Hussain', 'ahmed@example.com',  27),  -- BUG: duplicate email
    (4, '',              'noname@example.com', 19),  -- BUG: empty name
    (5, 'Ayesha Khan',   NULL,                 21),  -- BUG: missing email
    (6, 'Usman Tariq',   'usman@example.com', -3);   -- BUG: negative age

INSERT INTO orders (order_id, user_id, product, quantity, unit_price, status) VALUES
    (101, 1,   'Wireless Mouse',  1,  2499.00, 'delivered'),
    (102, 2,   'Mechanical Keyboard', 1, 8999.00, 'shipped'),
    (103, 99,  'USB-C Hub',       2,  3499.00, 'pending'),   -- BUG: user 99 does not exist (orphan)
    (104, 1,   'Laptop Stand',    0,  1999.00, 'pending'),   -- BUG: quantity 0
    (105, 2,   'Webcam',          1,   -500.00, 'cancelled'),-- BUG: negative price
    (106, 3,   'Headphones',      1,  5499.00, 'refunded'),  -- BUG: status outside allowed list
    (107, 1,   'Wireless Mouse',  1,  2499.00, 'delivered'); -- duplicate of order 101?

-- ---------- Check 1: duplicate emails ----------
-- Two accounts sharing one email breaks password reset and login.
SELECT email, COUNT(*) AS account_count
FROM app_users
WHERE email IS NOT NULL
GROUP BY email
HAVING COUNT(*) > 1;

-- ---------- Check 2: missing / empty required fields ----------
SELECT user_id, full_name, email
FROM app_users
WHERE full_name IS NULL OR TRIM(full_name) = ''
   OR email IS NULL OR TRIM(email) = '';

-- ---------- Check 3: values outside a sensible range ----------
SELECT user_id, full_name, age
FROM app_users
WHERE age < 0 OR age > 120;

-- ---------- Check 4: orphan records (broken foreign key) ----------
-- Orders pointing at a user that does not exist. LEFT JOIN keeps
-- every order; a NULL user row means the reference is broken.
SELECT o.order_id, o.user_id, o.product
FROM orders o
LEFT JOIN app_users u ON u.user_id = o.user_id
WHERE u.user_id IS NULL;

-- ---------- Check 5: invalid quantities and prices ----------
SELECT order_id, product, quantity, unit_price
FROM orders
WHERE quantity <= 0 OR unit_price < 0;

-- ---------- Check 6: status values outside the allowed list ----------
-- Catches typos and undocumented states leaking into production.
SELECT order_id, status
FROM orders
WHERE status NOT IN ('pending', 'shipped', 'delivered', 'cancelled');

-- ---------- Check 7: possible duplicate orders ----------
-- Same user, same product, same amount: worth a human look to
-- confirm it was not a double-submit / double-charge.
SELECT user_id, product, unit_price, COUNT(*) AS order_count
FROM orders
GROUP BY user_id, product, unit_price
HAVING COUNT(*) > 1;

-- ---------- Check 8: totals reconciliation ----------
-- The number a dashboard shows should match the raw data.
-- Revenue from delivered orders only:
SELECT COUNT(*) AS delivered_orders,
       SUM(quantity * unit_price) AS delivered_revenue
FROM orders
WHERE status = 'delivered';

-- ============================================================
-- How I use this in QA work:
-- 1. Run the checks after a test session / before a release.
-- 2. Any row returned becomes a bug report with the query and
--    the offending IDs as evidence (expected: zero rows).
-- 3. Re-run after the fix to verify -- the check itself is the
--    regression test for the data layer.
-- ============================================================
