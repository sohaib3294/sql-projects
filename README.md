# SQL Projects

SQL practice projects by **Sohaib bin Naseer** — schema design, joins,
aggregation, and data-validation queries, written while learning SQL for
backend development (MERN) and software QA work.

Every script in this repository is self-contained: schema, seed data, and
queries in one file, so it can be run top to bottom and the results checked
immediately.

## Projects

| File | What it covers |
| --- | --- |
| [`student-db.sql`](student-db.sql) | Student management database: tables, inserts, joins, and reports |
| [`ecommerce-queries.sql`](ecommerce-queries.sql) | Orders, revenue, and top-customer queries |
| [`library-management.sql`](library-management.sql) | Library system: authors, books, members, loans — availability, overdue loans, most-borrowed books, inactive members |
| [`data-validation-checks.sql`](data-validation-checks.sql) | SQL for QA: checks that catch duplicate emails, orphan records, invalid quantities/prices, and unknown status values in application data |

## Highlights

**Library Management** (`library-management.sql`)

- Normalised schema with primary/foreign keys, `UNIQUE`, `CHECK`, and
  `DEFAULT` constraints
- Copies-available report using `LEFT JOIN` so never-borrowed books still
  appear
- Overdue-loan report, most-borrowed ranking (`GROUP BY` + `LIMIT`),
  inactive members (`LEFT JOIN ... IS NULL`), late-return status (`CASE`),
  and never-borrowed books (`NOT EXISTS` subquery)

**Data Validation Checks** (`data-validation-checks.sql`)

- Written from a QA tester's point of view: the UI can look correct while
  the data underneath is wrong
- Demo tables intentionally contain bad rows (duplicate email, orphan
  order, negative price, unknown status); each check returns **zero rows
  when the data is clean**, so any row returned is a bug with evidence
- Covers duplicates, missing required fields, out-of-range values, broken
  references, invalid amounts, allowed-value lists, possible
  double-submits, and totals reconciliation

## How to run

With SQLite (no setup needed):

```bash
sqlite3 library.db < library-management.sql
sqlite3 qa-checks.db < data-validation-checks.sql
```

With MySQL:

```bash
mysql -u root -p < library-management.sql
```

The scripts use standard SQL; the only engine-specific line is
`PRAGMA foreign_keys = ON;` in `library-management.sql` (SQLite — remove it
for MySQL).

## Concepts practised

- Schema design: primary keys, foreign keys, `UNIQUE`, `CHECK`, `NOT NULL`,
  `DEFAULT`
- Joins: `INNER JOIN`, `LEFT JOIN` (including anti-joins with `IS NULL`)
- Aggregation: `COUNT`, `SUM`, `GROUP BY`, `HAVING`
- Subqueries: `NOT EXISTS`, correlated subqueries
- Conditional logic with `CASE`, sorting and limiting with `ORDER BY` /
  `LIMIT`
- Data-quality testing: duplicate detection, referential-integrity checks,
  range and allowed-value validation

## About

I'm a Computer Science student in Lahore, Pakistan, training in Software
Quality Assurance and building with the MERN stack. SQL is one of my main
focus areas alongside SQA (manual + automation) and web development.

- GitHub: [github.com/sohaib3294](https://github.com/sohaib3294)
- Portfolio: [sohaib3294.github.io](https://sohaib3294.github.io)
