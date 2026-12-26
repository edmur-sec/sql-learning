# Day 4 — Transactions, Foreign Keys, and My Own Database

Today: transactions (`BEGIN`, `COMMIT`, `ROLLBACK`), foreign key checks, and a database of my own that tracks my learning.
The experiments are in `sql/day4.sql`. The project is in `sql/schema.sql`, `sql/seed.sql`, and `sql/queries.sql`.

Block 3 (30 minutes): experiments on a copy of the Chinook database. The original `data/chinook.db` is not changed.

```bash
cp data/chinook.db data/play.db
sqlite3 data/play.db
```

## Exercise 1 — deleting an artist without the key check

Inside `BEGIN;` … `ROLLBACK;`, delete the artist with `ArtistId = 1` with foreign key checks turned off. Before rolling back, count the “orphan” albums with this `ArtistId` (there are 2).

```sql
PRAGMA foreign_keys;                                  -- 0, the check is off
BEGIN;
DELETE FROM Artist WHERE ArtistId = 1;
SELECT COUNT(AlbumId) FROM Album WHERE ArtistId = 1;  -- 2, “orphan” albums
DELETE FROM Album WHERE ArtistId = 1;                 -- an extra check
SELECT COUNT(AlbumId) FROM Album WHERE ArtistId = 1;  -- 0
ROLLBACK;
SELECT COUNT(AlbumId) FROM Album WHERE ArtistId = 1;  -- 2, everything is back
```

**What I saw.** The artist disappeared from the `Artist` table, but the albums stayed in the `Album` table: their `ArtistId = 1` points to a row that no longer exists. These are the “orphans.” The database allowed this because the foreign key check is off, even though the `FOREIGN KEY` is declared in the `Album` schema.

Then I also deleted the albums themselves and got 0. Everything was inside a transaction started with `BEGIN`, so `ROLLBACK` undid both deletions.

**Addition.** Deleting the albums creates new “orphans” one level down: 18 tracks in `Track` refer to these two albums (by `AlbumId`). Without the key check, the database does not prevent this either.

## Exercise 2 — the same with the key check

Repeat after `PRAGMA foreign_keys = ON;`. A `FOREIGN KEY constraint failed` error should appear.

```sql
PRAGMA foreign_keys = ON;                    -- before BEGIN: it has no effect inside a transaction
BEGIN;
DELETE FROM Album WHERE ArtistId = 1;        -- Error: FOREIGN KEY constraint failed
DELETE FROM Artist WHERE ArtistId = 1;       -- Error: FOREIGN KEY constraint failed
SELECT * FROM Artist WHERE ArtistId = 1;
ROLLBACK;
```

**What I saw.** Both attempts to delete ended with an error:

- the artist cannot be deleted because albums refer to it (`Album.ArtistId` → `Artist.ArtistId`);
- the albums cannot be deleted because tracks refer to them (`Track.AlbumId` → `Album.AlbumId`).

**Why.** While a foreign key in another table refers to a row, this “parent” row cannot be deleted, otherwise “orphans” would appear. The relationship is always declared in the schema, and `PRAGMA foreign_keys = ON` turns on its enforcement. In Exercise 1 the check was off, so the deletion went through.

## Exercise 3 — prices of jazz tracks

In a transaction, raise the prices of all jazz tracks by 10%, check the result, roll back, and make sure the prices are back.

```sql
BEGIN;
UPDATE Track SET UnitPrice = UnitPrice + (UnitPrice * 10 / 100)
WHERE TrackId IN (SELECT TrackId FROM Track
                  WHERE GenreId = (SELECT GenreId FROM Genre WHERE Name = 'Jazz'));
-- check: jazz tracks cost 1.089
ROLLBACK;
-- check: 0.99 again
```

| Jazz tracks (130) | Price per track | Sum of prices |
|---|---|---|
| before `UPDATE` | 0.99 | 128.70 |
| after `UPDATE` | 1.089 | 141.57 |
| after `ROLLBACK` | 0.99 | 128.70 |

**Mistake and lesson.** The first time I updated `InvoiceLine.UnitPrice` instead of `Track.UnitPrice`. `Track` stores the current catalog price, and `InvoiceLine` stores the price at which a track has already been sold. Sales history must not be changed after the fact. `ROLLBACK` undid everything. Before an `UPDATE`, check which table holds the thing you are changing.

**A shorter way.** `GenreId` is right there in `Track`, so one subquery is enough:

```sql
UPDATE Track SET UnitPrice = UnitPrice * 1.1
WHERE GenreId = (SELECT GenreId FROM Genre WHERE Name = 'Jazz');
```

## Exercise 4 — a new artist and album

Add a new artist and an album for them. What `ArtistId` did the artist get, and why didn’t you have to specify it?

```sql
BEGIN;
INSERT INTO Artist (Name) VALUES ('DDT');
INSERT INTO Album (Title, ArtistId)
VALUES ('Garbage', (SELECT ArtistId FROM Artist WHERE Name = 'DDT'));
SELECT * FROM Album
WHERE ArtistId = (SELECT ArtistId FROM Artist WHERE Name = 'DDT');  -- AlbumId 348, ArtistId 276
COMMIT;
```

The artist got `ArtistId = 276`, and the album got `AlbumId = 348`. After `COMMIT`, the changes were saved in `data/play.db`.

**My mistakes along the way.**

- `VALUES(DDT)` without quotes: SQLite took `DDT` for a column name. Strings are written in single quotes: `'DDT'`.
- `INSERT ... WHERE`: `INSERT ... VALUES` has no `WHERE`, because it does not search for rows but creates a new one. The link is set by the `ArtistId` value inside `VALUES`.

**Why I didn’t have to specify `ArtistId`.** The database fills in the number itself, for convenience: it takes the largest existing one and adds one. You can also set the number manually.

This is how a column of type `INTEGER` declared as `PRIMARY KEY` works: in SQLite it becomes an alias for the internal row number (`rowid`). The `AUTOINCREMENT` keyword is not needed for this. Without it, the number of a deleted last row can be given to a new one. The same applies to `AlbumId`.

# Block 4 (90 minutes) — project: a database of my learning

I write the schema myself, following the requirements below.

| Table | What it stores | What it must include |
|---|---|---|
| `users` | tracker users | a unique login; the password in plain text for now (on purpose); the role is only `user` or `admin`, `user` by default |
| `platforms` | platforms: Bandit, Natas, HTB Academy, NetAcad, PortSwigger | a unique name, the site address |
| `challenges` | levels, modules, courses, labs | a foreign key to the platform; a category; difficulty from 1 to 5 via `CHECK` |
| `solves` | who solved what | foreign keys to the user and the challenge; a challenge counts once per user; date, minutes, note |

Relationships: platform → challenges is one-to-many; users ↔ challenges is many-to-many through `solves`.

## 1. `sql/schema.sql`

`PRAGMA foreign_keys = ON;` at the beginning and `DROP TABLE IF EXISTS` for every table, so that the file can be run again. Then `CREATE TABLE`.

- [x] done

Four tables: `Platforms`, `Users`, `Challenges`, `Solves`. The file runs twice in a row without errors.

**My mistakes along the way.**

- I forgot `;` after `CREATE TABLE` and a comma between columns.
- I put `DEFAULT 'User'` on the login, while the default value belongs to the role.
- `UNIQUE` does not forbid `NULL`, so required columns also need `NOT NULL`.
- `UNIQUE` on each column separately would have meant one challenge per platform and one solve per user. The pair must be unique: `UNIQUE (PlatformId, Title)` and `UNIQUE (UserID, ChallengeId)`.

## 2. `sql/seed.sql`

Real data: Bandit levels, Natas 0–5, HTB Academy modules, NetAcad courses, SQLBolt lessons. At least 3 users (me and two test ones, one `admin`), 20 challenges, and 20 solves. Passwords must be made up only: the repository will be public.

- [x] done

The database has 7 platforms, 3 users (one `admin`), 48 challenges, and 47 solves. NetAcad stays as a platform; I did not add its courses as challenges. The dates and minutes in the solves are approximate, from memory.

**My mistakes along the way:** missing `;` and commas between `VALUES` rows, an unclosed quote in an address. The double slash in the address had nothing to do with it: `nano` just highlights `//` as a comment.

## 3. Building the database

Two commands, which can be repeated as many times as you like:

```bash
sqlite3 data/tracker.db < sql/schema.sql
sqlite3 data/tracker.db < sql/seed.sql
```

- [x] checked: a second run passes without errors

Both commands run twice in a row without errors. Repeating only `seed.sql` does not work: it gives `UNIQUE constraint failed`, so `schema.sql` always goes first.

## 4. `sql/queries.sql` — 8 queries on my database

- [x] solved in each category (the task said “on each platform”; I changed it)
- [x] average time by category
- [x] challenges not solved yet
- [x] the longest solve
- [x] number of solves by day
- [x] platforms with more than five solves
- [x] share of solved challenges by platform, in percent
- [x] the last 5 solves with the challenge and platform names

### Query 1 — solved in each category

```sql
SELECT Category, COUNT(*) AS Solved
FROM Solves
JOIN Challenges ON Solves.ChallengeId = Challenges.id
GROUP BY Category;
```

Result: `linux` — 21, `sql` — 20, `web` — 6, 47 in total.

**My mistake:** at first I had `ChallengeId` instead of `COUNT(*)`. After `GROUP BY` it shows the challenge number from some single row of the group, not a count.

### Query 2 — average time by category

```sql
SELECT Category, AVG(Minutes)
FROM Solves
JOIN Challenges ON Solves.ChallengeId = Challenges.id
GROUP BY Challenges.Category;
```

Result (minutes): `linux` — 60.0, `sql` — 61.5, `web` — 90.0.

### Query 3 — challenges not solved yet

```sql
SELECT Challenges.Title, Solves.Minutes
FROM Solves
FULL JOIN Challenges ON Solves.ChallengeId = Challenges.id
WHERE Minutes IS NULL;
```

Result: one row, `SQL injection`.

`Minutes` is declared `NOT NULL`, so `NULL` here can mean only one thing: no solve was found for the challenge. The same can be written as `FROM Challenges LEFT JOIN Solves`.

### Query 4 — the longest solve

```sql
SELECT Challenges.Title, Minutes
FROM Solves
JOIN Challenges ON Solves.ChallengeId = Challenges.id
ORDER BY Minutes DESC
LIMIT 1;
```

Result: “Основной курс” (the main course on SQL Academy), 600 minutes.

### Query 5 — number of solves by day

```sql
SELECT COUNT(id) AS TotalInDay, SolvedAt
FROM Solves
GROUP BY SolvedAt
ORDER BY SolvedAt ASC;
```

Result: 32 days. One solve a day from November 3 to 23 and from December 14 to 19, four a day from December 22 to 26. 47 in total.

**My mistake:** at first I did not output `SolvedAt`, and the numbers alone did not show which day was which.

### Query 6 — platforms with more than five solves

```sql
SELECT Platforms.Name
FROM Solves
JOIN Challenges ON Solves.ChallengeId = Challenges.id
JOIN Platforms ON Challenges.PlatformId = Platforms.id
GROUP BY Platforms.Name
HAVING COUNT(Platforms.Name) > 5;
```

Result: `Bandit` and `SQLBolt`. `Natas` did not make it: it has exactly five solves.

### Query 7 — share of solved challenges by platform, in percent

```sql
SELECT Platforms.Name,
       ROUND(COUNT(DISTINCT Solves.ChallengeId) * 100.0 / COUNT(DISTINCT Challenges.id), 2)
FROM Challenges
JOIN Platforms ON Challenges.PlatformId = Platforms.id
LEFT JOIN Solves ON Solves.ChallengeId = Challenges.id
GROUP BY Platforms.Name;
```

Result: `PortSwigger` — 0; `Bandit`, `HTB Academy`, `Natas`, `SQL Academy`, `SQLBolt` — 100. `NetAcad` is not listed: it has no challenges.

**What I understood:** the share is “solved × 100 / total.” `LEFT JOIN` keeps the unsolved challenges, and `100.0` instead of `100` keeps the fractional part from being dropped.

### Query 8 — the last 5 solves

```sql
SELECT Platforms.Name, Challenges.Title, Solves.SolvedAt
FROM Solves
JOIN Challenges ON Solves.ChallengeId = Challenges.id
JOIN Platforms ON Challenges.PlatformId = Platforms.id
ORDER BY SolvedAt DESC
LIMIT 5;
```

Result: four solves on December 26 (SQLBolt lessons 16–18 and the `INSERT` and `DELETE` module on SQL Academy) and `Lesson 13` from SQLBolt on December 25.

The order of rows with the same date is not defined. To keep it stable, add a second sort key: `ORDER BY SolvedAt DESC, Solves.id DESC`.

## 5. `README.md` with a Mermaid relationship diagram

GitHub draws such diagrams in Markdown files by itself. An example of the syntax for one relationship, the rest follows the same pattern:

```
erDiagram
    PLATFORMS ||--o{ CHALLENGES : contains
```

In `README.md` these lines go inside a code block marked `mermaid`. The notation `||--o{` reads as: exactly one platform — zero or many challenges.

- [x] done

Three relationships were added to `README.md`: platform → challenges, user → solves, challenge → solves.

## Checking the constraints

- [x] Checked: the database rejects a duplicate login, the `superuser` role, and difficulty 7

```sql
INSERT INTO Users (Username, Password) VALUES ('Edmur', 'test');
-- UNIQUE constraint failed: Users.Username

INSERT INTO Users (Username, Password, Role) VALUES ('tester', 'test', 'superuser');
-- CHECK constraint failed: Role IN ('user', 'admin')

INSERT INTO Challenges (PlatformId, Title, Category, Difficulty) VALUES (6, 'Bandit 21', 'linux', 7);
-- CHECK constraint failed: Difficulty IN (1,2,3,4,5)
```

**Why (my explanation).** I created the database myself, so I know:

- the role can only be `user` or `admin`: the column has a `CHECK`, and it will not let `superuser` through;
- difficulty 7 is impossible: the `CHECK` lists only 1, 2, 3, 4, 5;
- a login cannot repeat: it has `UNIQUE`.

## Bonus

Challenge tags through a junction table, or tables with the `STRICT` keyword (SQLite will not let text into an `INTEGER` column in them).

_Not done yet._

# Through the attacker’s eyes (15 minutes)

- `UPDATE` without `WHERE` rewrites the whole table. An injection into `UPDATE` or `INSERT` is more dangerous than one into `SELECT`: the attacker does not read data but changes it, for example their own role. Hence the rule from web-week1: only server code sets the role, never a form.
- Plain-text passwords in `users` are a deliberate hole. On day 7 it will become one of the findings in the report, and I will close it.

## xkcd 327 “Exploits of a Mom”: how a child’s name breaks the school’s query

The situation is comical but scary. A mother gave her son a name that contains `DROP` and the name of the students table. When the name was entered into the database, the table with the students’ data was deleted.

**How it works.** The name in the comic is `Robert'); DROP TABLE Students;--`. The school’s program glues the query together from strings, for example like this:

```sql
INSERT INTO Students (name) VALUES ('Robert'); DROP TABLE Students;--');
```

- `'` closes the string too early;
- `)` and `;` finish the `INSERT`;
- `DROP TABLE Students;` runs as a separate statement;
- `--` turns the leftover `');` into a comment, so there is no error.

**Defense:** a parameterized query (as in the demo from day 2), so that the name stays plain text. A backup is needed to restore the data.

# Self-check questions

**1. How does `PRIMARY KEY` differ from `UNIQUE`?**
`PRIMARY KEY` is the main identifier of a row, and tables are usually linked by it. It is similar to `UNIQUE` in that the values cannot repeat. But a table has only one primary key, while it can have any number of `UNIQUE` constraints.

*Addition:* `UNIQUE` allows several `NULL`s, so a required column also needs `NOT NULL`.

**2. What happens in SQLite if you forget `PRAGMA foreign_keys = ON`?**
We checked this at the beginning of the day. Foreign key relationships will not be checked, deleting will not raise an error, and this can lead to problems.

*Addition:* “orphans” will remain. Without the check you can also insert a row that refers to something that does not exist.

**3. How is the many-to-many relationship built in my database?**
Through the `Solves` table: it has foreign keys that make it possible to join all four tables.

*Clarification:* the many-to-many relationship here is between users and challenges. `Solves` refers to `Users` and `Challenges`, and `UNIQUE (UserID, ChallengeId)` prevents a challenge from being counted twice. `Platforms` is connected through `Challenges` with a one-to-many relationship.

**4. What do `BEGIN`, `COMMIT`, and `ROLLBACK` do? What does the “A” in ACID stand for?**
`BEGIN` starts a transaction in which you can safely try out changes. `COMMIT` saves them to the database if you are happy with the result. `ROLLBACK` returns everything to how it was.

*Clarification:* a transaction works with the database itself, not with a copy of it. It is safe because changes can be undone before `COMMIT`.

*“A” is Atomicity* (I did not know this yet): a transaction is carried out completely or not at all. Half of the changes cannot remain.

**5. Why is `UPDATE` without `WHERE` dangerous, and how do you protect yourself?**
It changes every row in the table, so you need to specify a condition. Protection: work inside `BEGIN` and make backups so that you do not ruin the database.

*Addition:* before an `UPDATE`, it helps to run a `SELECT` with the same `WHERE` and see which rows it will affect.
