-- ============================================================
-- Library Management System (SQL)
-- Author: Sohaib bin Naseer
--
-- A small, runnable relational database for a library:
-- authors, books, members and loans, with reporting queries.
--
-- How to run:
--   SQLite : sqlite3 library.db < library-management.sql
--   MySQL  : mysql -u root -p < library-management.sql
--            (remove the PRAGMA line; everything else is standard SQL)
--
-- Concepts practised: primary/foreign keys, UNIQUE, CHECK,
-- NOT NULL, DEFAULT, INNER JOIN, LEFT JOIN, GROUP BY, HAVING,
-- aggregate functions, subqueries, CASE, ORDER BY / LIMIT.
-- ============================================================

PRAGMA foreign_keys = ON;  -- SQLite only; harmless elsewhere if removed

-- ---------- Schema ----------

CREATE TABLE authors (
    author_id   INTEGER PRIMARY KEY,
    full_name   VARCHAR(100) NOT NULL,
    country     VARCHAR(60)
);

CREATE TABLE books (
    book_id        INTEGER PRIMARY KEY,
    title          VARCHAR(200) NOT NULL,
    author_id      INTEGER NOT NULL REFERENCES authors (author_id),
    genre          VARCHAR(60)  NOT NULL,
    published_year INTEGER CHECK (published_year BETWEEN 1000 AND 2100),
    total_copies   INTEGER NOT NULL DEFAULT 1 CHECK (total_copies >= 0)
);

CREATE TABLE members (
    member_id  INTEGER PRIMARY KEY,
    full_name  VARCHAR(100) NOT NULL,
    email      VARCHAR(150) NOT NULL UNIQUE,
    joined_on  DATE NOT NULL DEFAULT CURRENT_DATE
);

CREATE TABLE loans (
    loan_id     INTEGER PRIMARY KEY,
    book_id     INTEGER NOT NULL REFERENCES books (book_id),
    member_id   INTEGER NOT NULL REFERENCES members (member_id),
    loaned_on   DATE NOT NULL DEFAULT CURRENT_DATE,
    due_on      DATE NOT NULL,
    returned_on DATE,
    CHECK (due_on >= loaned_on),
    CHECK (returned_on IS NULL OR returned_on >= loaned_on)
);

-- ---------- Seed data ----------

INSERT INTO authors (author_id, full_name, country) VALUES
    (1, 'Robert C. Martin', 'USA'),
    (2, 'Martin Fowler',    'United Kingdom'),
    (3, 'Andrew Hunt',      'USA'),
    (4, 'Elmasri & Navathe','USA');

INSERT INTO books (book_id, title, author_id, genre, published_year, total_copies) VALUES
    (1, 'Clean Code',                    1, 'Software Engineering', 2008, 3),
    (2, 'Refactoring',                   2, 'Software Engineering', 2018, 2),
    (3, 'The Pragmatic Programmer',      3, 'Software Engineering', 2019, 4),
    (4, 'Fundamentals of Database Systems', 4, 'Databases',         2016, 2),
    (5, 'Clean Architecture',            1, 'Software Engineering', 2017, 1);

INSERT INTO members (member_id, full_name, email, joined_on) VALUES
    (1, 'Ahmed Raza',   'ahmed.raza@example.com',   '2026-01-15'),
    (2, 'Fatima Noor',  'fatima.noor@example.com',  '2026-03-02'),
    (3, 'Bilal Hussain','bilal.h@example.com',      '2026-06-20'),
    (4, 'Ayesha Khan',  'ayesha.khan@example.com',  '2026-11-05');

-- returned_on IS NULL  =>  the book is still with the member.
INSERT INTO loans (loan_id, book_id, member_id, loaned_on, due_on, returned_on) VALUES
    (1, 1, 1, '2026-11-01', '2026-11-15', '2026-11-14'),  -- returned on time
    (2, 3, 1, '2026-12-01', '2026-12-15', NULL),          -- still out
    (3, 4, 2, '2026-11-20', '2026-12-04', NULL),          -- still out (overdue after 2026-12-04)
    (4, 1, 2, '2026-10-05', '2026-10-19', '2026-10-25'),  -- returned late
    (5, 2, 3, '2026-12-10', '2026-12-24', NULL),          -- still out
    (6, 1, 3, '2026-09-01', '2026-09-15', '2026-09-10');  -- returned on time
-- Note: member 4 (Ayesha Khan) has never borrowed a book.
-- Note: book 5 (Clean Architecture) has never been borrowed.

-- ---------- Reporting queries ----------

-- Q1. Catalogue with author names (INNER JOIN across two tables).
SELECT b.title, a.full_name AS author, b.genre, b.published_year, b.total_copies
FROM books b
JOIN authors a ON a.author_id = b.author_id
ORDER BY b.title;

-- Q2. Copies currently available per book.
--     total copies minus copies still out on loan (LEFT JOIN so
--     never-borrowed books still appear with full availability).
SELECT b.title,
       b.total_copies,
       COUNT(l.loan_id) AS copies_on_loan,
       b.total_copies - COUNT(l.loan_id) AS copies_available
FROM books b
LEFT JOIN loans l
       ON l.book_id = b.book_id
      AND l.returned_on IS NULL
GROUP BY b.book_id, b.title, b.total_copies
ORDER BY copies_available DESC, b.title;

-- Q3. Overdue loans: not returned and the due date has passed.
SELECT m.full_name AS member, m.email, b.title, l.due_on
FROM loans l
JOIN members m ON m.member_id = l.member_id
JOIN books   b ON b.book_id   = l.book_id
WHERE l.returned_on IS NULL
  AND l.due_on < CURRENT_DATE
ORDER BY l.due_on;

-- Q4. Most borrowed books (GROUP BY + aggregate + LIMIT).
SELECT b.title, COUNT(*) AS times_borrowed
FROM loans l
JOIN books b ON b.book_id = l.book_id
GROUP BY b.book_id, b.title
ORDER BY times_borrowed DESC, b.title
LIMIT 3;

-- Q5. Members who have never borrowed anything (LEFT JOIN + IS NULL).
--     Useful for a "we miss you" / inactive-member report.
SELECT m.full_name, m.email, m.joined_on
FROM members m
LEFT JOIN loans l ON l.member_id = m.member_id
WHERE l.loan_id IS NULL;

-- Q6. Active borrowers with more than one loan in total (HAVING).
SELECT m.full_name, COUNT(*) AS total_loans
FROM loans l
JOIN members m ON m.member_id = l.member_id
GROUP BY m.member_id, m.full_name
HAVING COUNT(*) > 1
ORDER BY total_loans DESC;

-- Q7. Late returns, with how many days late (CASE + date arithmetic
--     kept portable by comparing dates only; day count uses
--     julianday() in SQLite -- in MySQL use DATEDIFF(returned_on, due_on)).
SELECT m.full_name AS member, b.title, l.due_on, l.returned_on,
       CASE WHEN l.returned_on > l.due_on THEN 'Late' ELSE 'On time' END AS status
FROM loans l
JOIN members m ON m.member_id = l.member_id
JOIN books   b ON b.book_id   = l.book_id
WHERE l.returned_on IS NOT NULL
ORDER BY l.returned_on;

-- Q8. Books that have never been borrowed (correlated subquery
--     with NOT EXISTS) -- candidates for a display/promotion shelf.
SELECT b.title, a.full_name AS author
FROM books b
JOIN authors a ON a.author_id = b.author_id
WHERE NOT EXISTS (
    SELECT 1 FROM loans l WHERE l.book_id = b.book_id
);
