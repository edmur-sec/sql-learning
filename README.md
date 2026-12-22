# SQL learning

My notes and exercises from learning SQL, using SQLite and the [Chinook](https://github.com/lerocha/chinook-database) sample database (an online music store).

## Day 1 — SELECT basics

- [Notes (English)](notes/day1.en.md) — what each of the 11 Chinook tables stores, primary and foreign keys, and answers to the self-check questions.
- [Notes (Russian)](notes/day1.md) — the original Russian version of the same notes.
- [Queries](sql/day1.sql) — `SELECT`, `WHERE`, `DISTINCT`, `ORDER BY`, `LIMIT` / `OFFSET`, `AND` / `OR`, `LIKE`.

## How to run

The database file is not included in this repository. Download `chinook.db` (SQLite version) into `data/`, then run:

```bash
sqlite3 data/chinook.db < sql/day1.sql
```
