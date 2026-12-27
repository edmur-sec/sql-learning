# Day 5 — Python, PostgreSQL, and Access Rights

Today: a program, `tracker.py`, that works with my `data/tracker.db` database through the `sqlite3` module; porting the schema to PostgreSQL; and a lab on access rights.
I write the code myself, one item at a time, with a check after each item. The SQL from blocks 4 and 5 is collected in `sql/day5.sql`.

# Block 2 (75 minutes) — `tracker.py`

## Requirements

1. Connect to `data/tracker.db` and immediately run `PRAGMA foreign_keys = ON`.
2. Functions: `find_user(username)` returns the user row or `None`; `search_challenges(term)` searches challenges by part of the title; `add_solve(...)` inserts a solve inside `with con:`; `stats()` counts solves per platform.
3. A menu using `input()`: find a challenge, add a solve, statistics, exit.
4. All queries use `?` placeholders only, including the `LIKE` search.
5. Catch a repeated solve of the same challenge with `sqlite3.IntegrityError` and print a clear message without the exception text.

Note for later: on day 7 I will make a vulnerable copy of `search_challenges`.

## Item 1 — connection and foreign keys

- [x] done

```python
import sqlite3

con = sqlite3.connect('data/tracker.db')
cur = con.cursor()
con.execute('PRAGMA foreign_keys = ON;')
print(con.execute("PRAGMA foreign_keys").fetchone())
```

Output: `(1,)` — the foreign key check is on.

**To remember.** `PRAGMA foreign_keys` applies only to the current connection, so it has to be turned on every time. The relative path `data/tracker.db` is resolved from the folder the program is started in, so run it from the project folder.

## Item 2 — functions

- [x] `find_user(username)`
- [x] `search_challenges(term)`
- [x] `add_solve(...)`
- [x] `stats()`

### `find_user`

```python
def find_user(Username):
    return con.execute('SELECT * FROM Users WHERE Username = ?', (Username,)).fetchone()
```

For an existing login it returns the row `(id, Username, Password, Role)`; for `nobody` it returns `None`. `SELECT *` includes the password, so the whole row should not be printed to the user.

### `search_challenges`

```python
def search_challenges(term):
    pattern = f"%{term}%"
    return con.execute(
        "SELECT id, title FROM Challenges WHERE title LIKE ?",
        (pattern,),
    ).fetchall()
```

| Search | Result |
|---|---|
| `'lesson'` | 18 challenges, `Lesson 1` … `Lesson 18` |
| `'Bandit'` | 21 challenges, `Bandit 0` … `Bandit 20` |
| `'Python'` | `[]` |

**To remember.** `%` is added to the value in Python, while the SQL keeps a bare `?`. In SQLite, `LIKE` ignores case only for Latin letters: `'lesson'` finds `Lesson`, but Russian titles have to be typed in the same case.

### `add_solve`

```python
def add_solve(UserId, Challengeid, Minutes, Note):
    with con:
        con.execute(
            "INSERT INTO Solves (UserId, Challengeid, SolvedAt, Minutes, Note) "
            "VALUES (?, ?, date('now'), ?, ?)",
            (UserId, Challengeid, Minutes, Note),
        )
```

Check with `add_solve(3, 1, 15, "test")`: the row `id 48, UserID 3, ChallengeId 1, 2026-12-27, 15, test` appeared.

**To remember.** `with con:` commits on success and rolls back on error, but it does not close the connection.

### `stats`

```python
def stats():
    return con.execute("SELECT platforms.name, COUNT(*) AS Solved " \
    "FROM Solves JOIN Challenges ON Solves.ChallengeId = Challenges.id  " \
    "JOIN Platforms ON Platforms.id = challenges.platformID" \
    " GROUP BY PlatformID;"
    ).fetchall()
```

| Platform | Solved |
|---|---|
| SQLBolt | 19 |
| SQL Academy | 2 |
| Natas | 5 |
| HTB Academy | 1 |
| Bandit | 21 |

48 in total: 47 of my solves and one test solve by `God`.

**To remember.** Strings inside parentheses are joined automatically, so the `\` line continuation is not needed. It is clearer to group by the column that is shown: `GROUP BY Platforms.name`.

## Item 3 — menu

- [x] done

The menu texts are in Russian and English, as in my program: 1 — find a challenge, 2 — add a solve, 3 — statistics, 0 — exit.

```python
while True:
    print("\n1 — найти задание\n2 — добавить решение\n3 — статистика\n0 — выход")
    choice = (input("Выбор: "))

    if choice == "1":
        word = input("Часть названия: ")
        for Challenge_id, title in search_challenges(word):
            print(Challenge_id, title)
    elif choice == "2":
        login = input("Enter Your login: ")
        user = find_user(login)
        if user is None:
            print("User does not exist")
        else:
            UserId = (user[0])
            Challengeid = int(input('Enter ChallengeId: '))
            Minutes = int(input("How many minutes did you spend?: "))
            Note = input('Enter a note: ')
            try:
                add_solve(UserId, Challengeid, Minutes, Note)
            except sqlite3.IntegrityError:
                print('This Challenge is already complete or does not exist!')
            else:
                print('This Challenge is noted!')
    elif choice == "3":
        for name, solved in stats():
            print(name, ':', solved)
    elif choice == '0':
        break
    else:
        print("Нет такого пункта")
```

Checked: search, statistics line by line, unknown login (nothing is written), exit.

## Item 4 — `?` placeholders

- [x] checked in all queries

Every value from `input()` reaches a query only through `?`: the login in `find_user`, the search word in `search_challenges` (together with `%`), and four values in `add_solve`. `stats` takes no outside values.

## Item 5 — repeated solve

- [x] done

```python
try:
    add_solve(UserId, Challengeid, Minutes, Note)
except sqlite3.IntegrityError:
    print('This Challenge is already complete or does not exist!')
else:
    print('This Challenge is noted!')
```

Checked on a copy of the database: challenge `999` shows the message from `except`; a new challenge `2` for `God` shows `This Challenge is noted!`; the same challenge again shows the `except` message. The exception text is not printed.

# My mistakes and lessons

- **`find_user` returned only the login.** `SELECT Username` returns one column, but the task asks for the user row: `add_solve` needs the user's `id`. `SELECT` should list the columns that are needed later.
- **`add_solve`: the date both in the parameters and in SQL.** If `date('now')` supplies the date, it must not be in the function parameters or in the tuple. The tuple has exactly as many values as there are `?` marks, not as many as there are columns.
- **The menu asked for the user number instead of the login.** People know their login, not their `id`. Ask for the login, call `find_user`, check for `None`, and pass `user[0]` to `add_solve`.
- **Statistics were printed as a list of tuples.** `print(stats())` shows the data “as is”; for reading it needs a loop: `for name, count in stats()`.
- **Code after `if`/`else` always runs.** `add_solve` was outside `else`, so with an unknown login the program still asked for data and crashed with `NameError`. If a correct login had been entered before, the old number would have stayed in `UserId` and the solve would have been written to the wrong person. Everything that depends on the found user must be indented inside `else`.
- **The `IntegrityError` message named only one cause.** For a non-existent challenge `999` the program said it was already solved. This error happens both for a duplicate (`UNIQUE`) and for a reference to a missing row (`FOREIGN KEY`), so the text must fit both cases.
- **`else` after `try` is the success branch.** I put the “challenge does not exist” message there, but `else` runs only when there was no error. Both reasons for failure belong in `except`, and `else` holds the success message.
- **`except sqlite3.IntegrityError or None`.** It causes no error, but `or None` does nothing: Python evaluates the expression and just gets `sqlite3.IntegrityError`. Several exceptions are listed as a tuple: `except (ValueError, TypeError):`.
- **I expected an error right after entering the challenge number.** The database checks constraints only at the moment of `INSERT`, which happens in `add_solve`, after all the questions. So the program first asks for minutes and a note and only then reports the failure. To refuse earlier, the number has to be checked with a separate `SELECT`.

# Self-check questions

**1. Why does a placeholder protect against injection, while escaping quotes by hand is a bad idea?**
A placeholder turns the information into a variable, and that protects. Escaping quotes is vulnerable to SQL injection because it takes the input string directly.

*Clarification:* with `?`, the query text and the values are sent to the database separately. The database parses the query first and only then puts in the value, so the value always stays data and cannot become a command. Manual escaping still glues the input into the query text: forgetting it once, or missing a case (for example, a number without quotes, where there is nothing to escape), is enough for an injection.

**2. What does `with con:` do, and how is it similar to `BEGIN`, `COMMIT`, and `ROLLBACK`?**
`BEGIN` is a trial change, `COMMIT` finalizes it, `ROLLBACK` brings things back. `with con:` is similar: it makes changes but does not put them into the table until `COMMIT` happens.

*Clarification:* there is no need to write `COMMIT`: `with con:` does it itself if the block finishes without errors, and does `ROLLBACK` on an exception. The `sqlite3` module opens a transaction before `INSERT`, `UPDATE`, or `DELETE`. The connection stays open after the block.

**3. Why can't a sort column name be passed as a placeholder, and what should be done instead?**
At first I did not understand the question. I guessed that the column name could simply be written into the query text.

*Clarification:* `?` substitutes only values, not column or table names and not keywords. `ORDER BY ?` with the value `'title'` sorts by the same constant string for every row: there is no error, but no sorting either. The name is indeed written into the text, but only from your own list of allowed names, never what the user typed:

```python
COLUMNS = {"1": "title", "2": "year"}
column = COLUMNS.get(input("Sort by: 1 — title, 2 — year: "), "title")
rows = con.execute(f"SELECT title, year FROM books ORDER BY {column}").fetchall()
```

**My conclusion.** `?` is for passing user values safely. A column name is written into the query text, but only from pre-approved options, and that also protects against malicious input.

**4. What is peer authentication in PostgreSQL?**
My answer: it is assigning roles and defining what we are and are not allowed to do, that is, our level of access.

*Correction:* I mixed up authentication and authorization. **Authentication** answers “who are you?”, **authorization** answers “what are you allowed to do?” (roles and `GRANT`). With peer authentication, on a local connection PostgreSQL asks the operating system for the Linux user name and lets you in as the role with the same name, without a password. That is why `psql -d tracker` logs in as my own role, and `sudo -u postgres psql` as `postgres`. The login method is configured in `pg_hba.conf`.

**5. Which role should a web application use for the database, and why not `postgres`?**
My answer: a role with the least privileges, preferably read-only. If the role can change data, and even more so if it is `postgres`, an injection has severe consequences: deleted tables, deleted users, and so on.

*Clarification:* least privilege means “exactly as much as the work needs”, not always read-only. My program adds solves, so its role needs `SELECT` and `INSERT` on `solves`, but not `DELETE`, not `DROP`, and not ownership of the tables.

**My conclusion.** First authentication checks who we are and whether we may come in. Then authorization defines what we may do. This works the same way not only in SQL but also on the web and in networks.

*Addition:* the third part is **accounting** (audit): recording who did what and when. Together they are called **AAA**.

# Block 4 (40 minutes) — porting the schema to PostgreSQL

Copy `sql/schema.sql` to `sql/schema_pg.sql`, adapt it for PostgreSQL, and load it into the `tracker` database.

- PostgreSQL has no `PRAGMA`: foreign keys are always checked.
- Automatic numbering is written as `GENERATED ... AS IDENTITY`.
- Types are strict: text cannot go into an `INTEGER` column.
- Explicit `id` values are better removed from `seed.sql`, with foreign keys set by a subquery on a unique name: such a file works in both database systems.

- [x] 1. Connect to the `tracker` database
- [x] 2. Write `sql/schema_pg.sql`
- [x] 3. Load the schema and check the tables
- [x] 4. Rewrite `sql/seed.sql` without explicit `id` values (file `sql/seed_pg.sql`)
- [x] 5. Load the data and compare with SQLite
- [x] 6. Check strict typing

## `sql/schema_pg.sql`

The full file is in [sql/schema_pg.sql](../sql/schema_pg.sql). It differs from the SQLite version in two things: there is no `PRAGMA`, and every `id` is declared like this:

```sql
id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
```

## Loading the schema

`\i sql/schema_pg.sql` was run twice in a row: the first time with “table does not exist, skipping” notices, the second time without them. `\dt` shows four tables, and `\d solves` shows two foreign keys and `UNIQUE (userid, challengeid)`.

**To remember.** PostgreSQL folds unquoted names to lower case: `Platforms` became `platforms`, and `UserID` became `userid`. Queries may use any case as long as the name is not in double quotes.

## `sql/seed_pg.sql` — data without explicit `id` values

I wrote the pattern (`platforms`, `Users`, the first 11 rows of `Challenges`); Claude converted the remaining rows with a script following it.

```sql
INSERT INTO Challenges (PlatformId, Title, Category, Difficulty) VALUES
((SELECT id FROM platforms WHERE name = 'SQLBolt'), 'Lesson 1', 'sql', 2);

INSERT INTO Solves (UserID, ChallengeId, SolvedAt, Minutes) VALUES
((SELECT id FROM users WHERE username = 'Edmur'), (SELECT id FROM challenges WHERE title = 'Lesson 1'), '2026-12-22', 25);
```

Checked: in SQLite the data matches what `seed.sql` loads; in PostgreSQL a trial load with a rollback gave 7 platforms, 3 users, 48 challenges, 47 solves, and 3030 minutes.

**To remember.** A subquery goes in its own parentheses. Looking something up by name is reliable only if the name does not repeat.

## Comparison with SQLite

| Platform | SQLite (`tracker.db`) | PostgreSQL |
|---|---|---|
| Bandit | 21 | 21 |
| HTB Academy | 1 | 1 |
| Natas | 5 | 5 |
| PortSwigger | 1 | no row |
| SQL Academy | 2 | 2 |
| SQLBolt | 19 | 18 |

**Why they differ.** `tracker.db` has two solves added from the program: a test `Lesson 1` by `God` (SQLBolt) and `SQL injection` by `Edmur` (PortSwigger). They are not in `seed_pg.sql`, so PostgreSQL has 47 solves and SQLite has 49. With a plain `JOIN`, a platform without solves does not appear in the output.

## Strict typing

The same `INSERT` with `'долго'` (“long”) in the `Minutes` column:

| Database | Result |
|---|---|
| PostgreSQL | error: invalid input syntax for type integer, the row is not added |
| SQLite (a copy, `data/play.db`) | the row is added, and `Minutes` holds the text `долго` |

**My conclusion.** PostgreSQL is much stricter. SQLite lets through a value whose type does not match the declared one.

**Why this is dangerous.** There is no error, but the statistics lie: `SUM` and `AVG` count such text as 0 while still counting the row. On the copy, `AVG(Minutes)` is 62.1 instead of 63.4 without that row.

**How to protect yourself in SQLite.** A table with the `STRICT` keyword does not accept text in an `INTEGER` column. In the program, `int(input(...))` protects against this.

# Block 5 (30 minutes) — access rights lab in PostgreSQL

I look up the commands in the [GRANT documentation](https://www.postgresql.org/docs/current/sql-grant.html).

- [x] 1. As the superuser (`sudo -u postgres psql tracker`), create the role `tracker_ro` without login and grant it to my own role
- [x] 2. Give `tracker_ro` read access only: connect to the database, use the `public` schema, `SELECT` on all tables
- [x] 3. `SET ROLE tracker_ro;` — `SELECT` works, `INSERT` and `DELETE` give `permission denied`; return with `RESET ROLE;`
- [x] 4. Look at the result in the catalog: `\dp` and `\du`
- [x] 5. Answer: what can an attacker do through an injection if the application connects as `tracker_ro`, as the table owner, or as `postgres`?

## Item 1 — the `tracker_ro` role

```sql
CREATE ROLE tracker_ro NOLOGIN;
GRANT tracker_ro TO anonim;
```

**What I understood.** `CREATE ROLE` and `GRANT` must name the same role. `tracker_ro` cannot be used to log in; it is a set of rights that is given to another role. It gets the read rights themselves in item 2. `anonim` remains the table owner and can do anything; the restrictions apply only after `SET ROLE tracker_ro`.

## Item 2 — read rights

```sql
GRANT CONNECT ON DATABASE tracker TO tracker_ro;
GRANT USAGE ON SCHEMA public TO tracker_ro;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO tracker_ro;
```

In `\dp`, all four tables got the line `tracker_ro=r/anonim`: `r` means read, and after `/` is who granted the right. The owner has `anonim=arwdDxtm`, all rights (`a` — insert, `r` — read, `w` — update, `d` — delete).

**To remember.** `ALL TABLES` applies to the tables that exist now. If they are recreated with `schema_pg.sql`, the rights have to be granted again.

## Item 3 — checking the restrictions

| Command | Role | Result |
|---|---|---|
| `SELECT ... FROM challenges LIMIT 3` | `tracker_ro` | 3 rows |
| `INSERT INTO platforms ...` | `tracker_ro` | permission denied for table platforms |
| `DELETE FROM solves WHERE id = 1` | `tracker_ro` | permission denied for table solves |
| `INSERT INTO platforms ...` after `RESET ROLE` | `anonim` | `INSERT 0 1` |

**My conclusion.** As `tracker_ro` you can only read: `SELECT` runs without problems, while `INSERT` and `DELETE` end with a clear error. After `RESET ROLE` all rights came back, and the same insert went through. It shows clearly what access rights affect and how important they are.

## Item 4 — the catalog

`\dp` shows table rights (the output is explained in item 2), `\du` shows the roles: `anonim`, `postgres` (superuser), and `tracker_ro` (cannot log in). `\du` does not show which role is granted to whom; `\drg` does.

## Item 5 — what an attacker can do through an injection

**`tracker_ro` (read only).** My answer: the rights are the most limited, so this is the safest. The attacker can read everything, copy the data, and sell it, but cannot make changes.

*Addition:* reading is a lot too. Passwords in `users` are stored in plain text, including the administrator `God`, and with them one can log in to the application “legitimately”.

**Table owner (`anonim`).** My answer: this is scarier; anything can be done with the tables, data can be changed and wrong data inserted.

*Addition:* besides the data, the tables themselves can be changed: dropped (`DROP TABLE`), stripped of constraints, and the attacker can give themselves the `admin` role in the application.

**`postgres` (superuser).** My answer: this is really scary. The attacker takes full control of the database, can delete other users, and manages access rights.

*Addition:* not just `tracker` suffers, but every database on the server. A superuser can also run operating system commands (`COPY ... TO PROGRAM`), so the attack goes beyond the database.

**Conclusion: the principle of least privilege.** An application gets only the rights it needs to work. This does not remove an injection, but it reduces the damage. The protection against injection itself is parameterized queries, and against leaked passwords it is storing hashes instead of passwords.

## Mistakes in block 5

- **`GRANT postgres TO anonim`.** I gave my role the superuser instead of `tracker_ro`. In `GRANT what TO whom`, “what” is the role whose rights are received. Such a grant allows doing anything with the database through `SET ROLE postgres`. It is undone with `REVOKE postgres FROM anonim;`.
- **The name `lider` instead of `tracker_ro`.** The role name comes from the task.
- **Item 2: a file name instead of the database name, and the wrong role.** `schema_pg` is the file `sql/schema_pg.sql`, while the database is called `tracker`. Rights go to whoever follows `TO`: it has to be `tracker_ro`, not `anonim`. `anonim` owns the tables and already has the rights.

# Through the eyes of an attacker (15 minutes)

- **Names cannot be parameterized.** `?` (in `psycopg`, `%s`) substitutes only values. Table and column names need a whitelist. `%s` in `psycopg` is a placeholder, not Python string formatting.
- **One call, one query.** `execute()` in `sqlite3` answers two queries separated by `;` with `ProgrammingError`. `executescript()` runs any number of them, so user data must never go into it.
- **Least privilege.** An injection works with the rights of the role the application uses to connect.

## My conclusions

A placeholder is the best protection against SQL injection: it prevents the break-in itself. Access rights are another level: if the attacker is already inside, they stop the worst actions, that is, they reduce what the attacker can do. `execute` runs one query; interestingly, there are also `executemany` and `executescript`.

*Clarifications:*

- `executemany` is **not** several different queries but one query repeated with different sets of values: `con.executemany("INSERT INTO t VALUES (?)", [(1,), (2,)])`. It also rejects two queries separated by `;`. Only `executescript` runs several different queries.
- In `psycopg`, the ban on two queries applies when parameters are passed. Without parameters, `execute()` can run several, so gluing input into a query is especially dangerous there.

# Conclusion: SQLite and PostgreSQL

SQLite and PostgreSQL work differently. PostgreSQL is stricter, both about values and about syntax.

What I saw myself:

| What | SQLite | PostgreSQL |
|---|---|---|
| Text in an `INTEGER` column | accepted (unless the table is `STRICT`) | error |
| Foreign keys | checked after `PRAGMA foreign_keys = ON` | always checked |
| Automatic numbering | `INTEGER PRIMARY KEY` | `GENERATED ... AS IDENTITY` |
| Roles and rights | none, access is set by the database file permissions | `CREATE ROLE`, `GRANT`, `REVOKE` |

*Clarification:* PostgreSQL is not a table but a DBMS (database management system), like SQLite. They also differ in design: SQLite is a library and a single file, while PostgreSQL is a separate server that you connect to.
