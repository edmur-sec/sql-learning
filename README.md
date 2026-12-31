# SQL learning

My notes and exercises from learning SQL over one week, using SQLite, PostgreSQL and the [Chinook](https://github.com/lerocha/chinook-database) sample database (an online music store). The final project is a small learning tracker that I broke with SQL injection and then fixed: see the [report](REPORT.md). The week is finished, and the [retrospective](notes/retro.en.md) tells how it went.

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

## Day 5 — Python, PostgreSQL, and access rights

- [Notes (English)](notes/day5.en.md) — the Python tracker program, porting the schema to PostgreSQL, a read-only role lab, mistakes and lessons, and answers to the self-check questions.
- [Notes (Russian)](notes/day5.md) — the original Russian version of the same notes.
- [Tracker program](tracker.py) — a menu-driven `sqlite3` program: search challenges, add a solve, statistics; parameterized queries only.
- [PostgreSQL schema](sql/schema_pg.sql) and [data](sql/seed_pg.sql) — the tracker database without explicit `id` values.
- [Queries](sql/day5.sql) — `CREATE ROLE`, `GRANT`, `SET ROLE`, and a strict typing check.
- Python `sqlite3` warm-up: [create and fill a table](demo/SQL_base.py), then [read and update it](demo/SQL_base2.py).

## Day 6 — SQL injection

- [Notes (English)](notes/day6.en.md) — PortSwigger and HTB Academy labs, the defender's view (OWASP cheat sheet, tracker.py audit, input checks), mistakes and lessons, and self-check questions.
- [Notes (Russian)](notes/day6.md) — the original Russian version of the same notes.
- [Lab drafts](sql_injection/sql.injection.txt) — raw working notes from labs 1–3.

## Day 7 — Break your own database

> **Warning.** [`tracker_vulnerable.py`](tracker_vulnerable.py) is intentionally vulnerable and is meant only for learning in a local lab. Do not use it or copy code from it.

I wrote a vulnerable copy of my learning tracker, broke it, and fixed the original.

- **[Report (English)](REPORT.md)** — four findings with steps, evidence, severity, and fixes: authentication bypass, UNION injection, leak through error messages, plaintext passwords.
- [Report (Russian)](REPORT.ru.md) — the original Russian version of the report.
- [Fixed tracker](tracker.py) — parameterized queries, errors written to a log, registration and login with salted PBKDF2 hashes.
- [Evidence](notes/evidence) — program output before and after the fix.
- [Notes (Russian)](notes/day7.md) — how the work went, step by step, with mistakes and lessons.

## Day 8 — Self-check and retrospective

The last day of the week: 20 out of 20 on a quiz about days 1–7, 30 SQL problems on HackerRank, and the HackerRank SQL (Basic) certificate.

- **[Retrospective (English)](notes/retro.en.md)** — the week in numbers, every day with the places where I got stuck, what worked, what slowed me down, and what I take into the Flask week.
- [Retrospective (Russian)](notes/retro.md) — the original Russian version of the same text.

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

### Learning tracker

Run everything from the project folder, in this order. First create the tables (this deletes existing tracker data):

```bash
mkdir -p data
sqlite3 data/tracker.db < sql/schema.sql
```

`sql/seed.sql` contains no users, so create them in the program (item 2, "Create account"). The first account gets `id = 1`, and all solves in `sql/seed.sql` belong to it, so register before loading the data. To leave the program, log in and choose `0`.

```bash
python3 tracker.py
```

Then load the data and, if you want, run the day 4 queries:

```bash
sqlite3 data/tracker.db < sql/seed.sql
sqlite3 data/tracker.db < sql/queries.sql
```

New accounts always get the `user` role. To make one an administrator, put your username in place of `NAME`:

```bash
sqlite3 data/tracker.db "UPDATE Users SET Role='admin' WHERE Username='NAME'"
```

### Vulnerable version (local lab only)

It uses its own database with test users:

```bash
sqlite3 data/tracker_vulnerable.db < sql/schema_vulnerable.sql
sqlite3 data/tracker_vulnerable.db < sql/seed_vulnerable.sql
python3 tracker_vulnerable.py
```

### PostgreSQL

The PostgreSQL part of day 5 needs a `tracker` database. Change the role name `anonim` in `sql/day5.sql` to your own:

```bash
psql -d tracker -f sql/schema_pg.sql
psql -d tracker -f sql/seed_pg.sql
sudo -u postgres psql tracker < sql/day5.sql
```
