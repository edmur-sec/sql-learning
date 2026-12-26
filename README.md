# SQL learning

My notes and exercises from learning SQL, using SQLite and the [Chinook](https://github.com/lerocha/chinook-database) sample database (an online music store).

## Day 1 — SELECT basics

- [Notes (English)](notes/day1.en.md) — what each of the 11 Chinook tables stores, primary and foreign keys, and answers to the self-check questions.
- [Notes (Russian)](notes/day1.md) — the original Russian version of the same notes.
- [Queries](sql/day1.sql) — `SELECT`, `WHERE`, `DISTINCT`, `ORDER BY`, `LIMIT` / `OFFSET`, `AND` / `OR`, `LIKE`.

## Day 2 — Aggregates, grouping and CASE

- [Notes (English)](notes/day2.en.md) — `COUNT(*)` vs `COUNT(column)` vs `COUNT(DISTINCT ...)`, SQL injection basics ("through the eyes of an attacker"), and answers to the self-check questions.
- [Notes (Russian)](notes/day2.md) — the original Russian version of the same notes.
- [Queries](sql/day2.sql) — rounding, string concatenation, `NULL`, `COUNT` / `SUM` / `AVG`, `GROUP BY`, `HAVING`, `CASE`.
- [Injection demo](demo/injection_demo.py) — a small Python script showing how string concatenation turns input into code, and how a parameterized query stops it (local Chinook database only).

## Day 3 — JOINs, subqueries and UNION

- [Notes (English)](notes/day3.en.md) — mistakes and lessons (`ORDER BY ... DESC`, `JOIN` chains, counting distinct customers), the database schema via `sqlite_master`, `UNION` vs `UNION ALL`, terms, and answers to the self-check questions.
- [Notes (Russian)](notes/day3.md) — the original Russian version of the same notes.
- [Queries](sql/day3.sql) — `INNER JOIN` / `LEFT JOIN` / `RIGHT JOIN`, self-join, multi-table `JOIN` chains, `GROUP BY` over joins, subqueries, `UNION` / `UNION ALL`.

## Day 4 — Transactions, foreign keys, and my own database

- [Notes (English)](notes/day4.en.md) — transaction and foreign key experiments, the learning tracker project, mistakes and lessons, and answers to the self-check questions.
- [Notes (Russian)](notes/day4.md) — the original Russian version of the same notes.
- [Queries](sql/day4.sql) — `BEGIN` / `COMMIT` / `ROLLBACK`, `PRAGMA foreign_keys`, `UPDATE`, `DELETE`, `INSERT` (run on a copy of Chinook).
- Tracker project: [schema](sql/schema.sql), [data](sql/seed.sql) and [queries](sql/queries.sql) of a small database that tracks my learning.

```mermaid
erDiagram
    PLATFORMS ||--o{ CHALLENGES : contains
    USERS ||--o{ SOLVES : makes
    CHALLENGES ||--o{ SOLVES : has
```

## How to run

The database file is not included in this repository. Download `chinook.db` (SQLite version) into `data/`, then run:

```bash
sqlite3 data/chinook.db < sql/day1.sql
sqlite3 data/chinook.db < sql/day2.sql
sqlite3 data/chinook.db < sql/day3.sql
cp data/chinook.db data/play.db
sqlite3 data/play.db < sql/day4.sql
python3 demo/injection_demo.py
```

The learning tracker database from day 4 is built from the files in the repository:

```bash
sqlite3 data/tracker.db < sql/schema.sql
sqlite3 data/tracker.db < sql/seed.sql
sqlite3 data/tracker.db < sql/queries.sql
```
