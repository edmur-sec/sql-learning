**English** | [Русский](REPORT.ru.md)

# Vulnerability Testing of a Learning Tracker on SQLite

**Report for the "Break Your Own Database" project**

| | |
|---|---|
| **Date** | December 30, 2026 |
| **Author** | Edmur_Ross |
| **Target** | Console program `tracker_vulnerable.py`, an intentionally vulnerable copy of `tracker.py` |
| **Database** | SQLite, `data/tracker_vulnerable.db` with test users |
| **Environment** | Fedora Linux, Python 3, `sqlite3` module |
| **Method** | Manual testing, source code known to the author |
| **Scope** | Local lab only, no external systems were touched |

---

## Summary

Four vulnerabilities were found and reproduced in the vulnerable version of the tracker: an authentication bypass through SQL injection, a UNION injection in the search, a leak of the query structure through error messages, and passwords stored in plain text. Together they form a chain: the error reveals the number of columns, the injection extracts the users table, and the passwords in it are ready to use. All four are fixed in `tracker.py` and were retested with the same inputs.

| No. | Vulnerability | Where | Severity | Status |
|---|---|---|---|---|
| 1 | Authentication bypass through SQL injection | `tracker_vulnerable.py`, `login`, line 10 | High | Fixed |
| 2 | UNION injection through search | `tracker_vulnerable.py`, `search_challenges`, line 26 | High | Fixed |
| 3 | Information leak through error messages | `tracker_vulnerable.py`, lines 14–15 and 30–31 | Medium | Fixed |
| 4 | Plaintext passwords | `sql/schema_vulnerable.sql`, line 18 | High | Fixed |

---

## 1. Authentication bypass through SQL injection

**Severity:** High. Knowing a username is enough to log in to someone else's account, including the administrator's.

### What was found and where

Function `login`, line 10. The username and password are placed into the query text with an f-string, so user input becomes part of the SQL:

```python
query = f"SELECT * FROM Users WHERE username = '{username}' AND password = '{password}'"
```

### Steps to reproduce

1. Run `python3 tracker_vulnerable.py`.
2. Enter `God'-- ` as the username and any text as the password.

The database receives this query:

```sql
SELECT * FROM Users WHERE username = 'God'-- ' AND password = 'sssss'
```

The apostrophe closes the username string, and `--` turns the password check into a comment.

### Evidence

```
Please enter your username: God'--
Please Enter your password: sssss
Hello God, your status is admin
```

Full output: [`v1_before.txt`](notes/evidence/v1_before.txt).

### Impact

An attacker can log in without a password to any account whose username they know. A regular account exposes that user's data; an administrator account lets the attacker act with administrator rights.

### How it was fixed

The query is parameterized: the SQL text contains `?`, and the value is passed to `execute` separately. The database parses the query first and receives the input only as data, so the input cannot change the command. The password no longer takes part in the SQL; its hash is compared in Python (see section 4).

```python
query = "SELECT * FROM Users WHERE username = ?"
user = con.execute(query, (username,)).fetchone()
```

After the fix, the same input returns `Wrong password or User does not exist`: [`v1_after.txt`](notes/evidence/v1_after.txt).

---

## 2. UNION injection through search

**Severity:** High. The search field can be used to read the users table, including passwords.

### What was found and where

Function `search_challenges`, line 26. The search term is placed into the query with an f-string:

```python
query = f"SELECT id, title FROM Challenges WHERE title LIKE '{pattern}'"
```

### Steps to reproduce

1. Log in and choose menu item 1 (find a challenge).
2. Find the number of columns: `' ORDER BY 1--` and `' ORDER BY 2--` run, `' ORDER BY 3--` returns an error. So there are two columns.
3. Enter a query with the same number of columns:

```
' UNION SELECT username, password FROM Users--
```

The table and column names were known from the source code. Without it, they can be read the same way from the `sqlite_master` system table.

### Evidence

After the list of challenges, the program prints the contents of the `Users` table:

```
48 SQL injection
Edmur 12345
God 777
Test_user 54321
```

These are test accounts. Full output: [`v2_before.txt`](notes/evidence/v2_before.txt).

### Impact

An attacker gets the usernames and passwords of all users at once and can read any other table in the database.

### How it was fixed

The search is parameterized: the term, together with the `%` signs, is passed as a separate value and never touches the SQL text.

```python
pattern = f"%{term}%"
query = "SELECT id, title FROM Challenges WHERE title LIKE ?"
con.execute(query, (pattern,)).fetchall()
```

After the fix, the program looks for a challenge whose title literally contains `' UNION SELECT ...` and finds nothing: [`v2_v3_after.txt`](notes/evidence/v2_v3_after.txt).

---

## 3. Information leak through error messages

**Severity:** Medium. The leak does not give access to data by itself, but it makes the injection from section 2 much easier.

### What was found and where

Functions `login` (lines 14–15) and `search_challenges` (lines 30–31). When a database error occurs, the program prints the exception text and the whole SQL query to the user:

```python
except sqlite3.Error as e:
    print(e)
    print(query)
```

### Steps to reproduce

1. Log in and choose menu item 1 (find a challenge).
2. Enter `' ORDER BY 3--`.

### Evidence

```
1st ORDER BY term out of range - should be between 1 and 2
SELECT id, title FROM Challenges WHERE title LIKE '%' ORDER BY 3--%'
```

Full output: [`v2_before.txt`](notes/evidence/v2_before.txt).

### Impact

The program itself reveals the number of columns, the table name, and the place where the input lands. An attacker does not have to guess how the query is built.

### How it was fixed

The user sees only a general message ("Something went wrong, try again later", printed in Russian). The error text and the query are written to `data/tracker.log` with the `logging` module. The entered password is not logged, and the log file is excluded from the repository.

After the fix, `' ORDER BY 3--` causes no error: [`v2_v3_after.txt`](notes/evidence/v2_v3_after.txt). Error handling was tested separately: with a deliberately broken table name, the screen showed the general message and the details went to the log.

---

## 4. Plaintext passwords

**Severity:** High. Any leak of the `Users` table immediately reveals every password.

### What was found and where

The `Password TEXT` column in `sql/schema_vulnerable.sql` (line 18) stores passwords without any protection.

### Steps to reproduce

Follow the steps from section 2.

### Evidence

The output in section 2 shows the passwords as they are: `12345`, `777`, `54321`. There is nothing to guess or crack.

### Impact

An attacker can log in as any user right away. If the same password is used on other services, those are at risk too.

### How it was fixed

- A hash and a salt are stored instead of the password: PBKDF2-HMAC-SHA256 with 600,000 iterations (OWASP recommendation) and a random 16-byte salt, unique for each user.
- The `register` function creates a user: it generates the salt, computes the hash, and saves both. The role at registration is always `user`.
- The `login` function hashes the entered password with the salt from the database and compares the result with `hmac.compare_digest`.
- Users and passwords were removed from `seed.sql`.

After the fix, the table contains only hashes and salts: [`v4_after.txt`](notes/evidence/v4_after.txt).

A hash cannot be turned back into a password, but candidates can still be guessed. The salt and the high iteration count make guessing slow, but they do not save a weak password.

---

## Additional observation: a second query after `;`

Entering `'; DROP TABLE Users;--` in the search of the vulnerable version did not delete the table:

```
You can only execute one statement at a time.
```

The attack was stopped by the driver, not by the program's code: the `execute()` method of the `sqlite3` module runs only one statement per call. With `executescript()` or a different driver, the same injection could have worked, so this must not be relied on as protection.

## Retest after the fix

| Vulnerability | Before | After |
|---|---|---|
| 1. Authentication bypass, `God'-- ` | Logged in as administrator | Rejected |
| 2. UNION injection | Usernames and passwords of all users | Empty result |
| 3. Leak through errors, `' ORDER BY 3--` | Error text and SQL query | Empty result, no error |
| 4. Plaintext passwords | Passwords are readable | Only a hash and a salt |

## Known limitations

- The "add a solve" menu item asks for a username again and does not compare it with the logged-in user, so a solve can be recorded under someone else's name.
- The number of login attempts is not limited, and there are no password length requirements.
- The message `Username is already taken!` reveals which usernames exist.

## Recommendation: least privilege

SQLite has no roles: a program that opens the database file can do anything with it. On PostgreSQL, the application should get a separate role with rights only to the tables it needs: read `Challenges` and `Platforms`, read and insert into `Solves` and `Users`, with no `DROP`, `UPDATE`, or `DELETE`. Then, even if a new injection appears, the damage is limited to the rights of that role.

## Conclusion

The four vulnerabilities hit different points, so a single measure is not enough; defense in depth is needed. Parameterized queries keep input from becoming code, general error messages give the attacker no hints, hashing reduces the damage if the database leaks anyway, and limited rights keep one mistake from opening access to everything.

## Repository files

- `tracker_vulnerable.py` — vulnerable version
- `sql/schema_vulnerable.sql`, `sql/seed_vulnerable.sql` — its schema and test data
- `tracker.py`, `sql/schema.sql`, `sql/seed.sql` — fixed version
- `notes/evidence/` — program output before and after the fix
- `REPORT.md` — this report
- `REPORT.ru.md` — Russian version of the report

> **Disclaimer.** `tracker_vulnerable.py` is intentionally vulnerable and is meant only for learning in a local lab. Do not use it in production.
