# Day 2 — Aggregates, Grouping, and CASE

Today: rounding and string functions, `NULL`, aggregate functions (`COUNT`, `SUM`, `AVG`), `GROUP BY`, `HAVING`, `CASE`.
The queries are in `sql/day2.sql`.

## Notes

- **[HARD] Exercise 9 (CASE)** — the most difficult one of the day. I hadn’t covered `CASE` yet, so I solved it through trial and error. The main takeaways: `CASE ... END` goes inside `SELECT`; after `THEN` and `ELSE`, only the value follows (without `AS`); there is only one alias, after `END`; to count by category, you need `COUNT(*)` and `GROUP BY` on that alias.

## Exercise 10 — The difference between COUNT(*), COUNT(Company), and COUNT(DISTINCT Country)

| Expression | Result | What it counts |
|---|---|---|
| `COUNT(*)` | 59 | all rows in the `Customer` table |
| `COUNT(Company)` | 10 | rows where `Company` is not `NULL` |
| `COUNT(DISTINCT Country)` | 24 | the number of distinct countries (no duplicates and no `NULL` values) |

**Explanation:**

- `COUNT(*)` counts all rows in the table, that is, all customers: 59. Column values are not checked, so `NULL` values do not affect the result.
- `COUNT(Company)` counts rows based only on the `Company` column and skips those where the value is `NULL` (no company specified): 10. The remaining 49 customers did not specify a company. This is exactly `59 - 10`, as in Exercise 3.
- `COUNT(DISTINCT Country)` counts distinct values in `Country`, excluding duplicates: 24. Countries in the table are duplicated (for example, Germany or France appear multiple times), but `DISTINCT` counts each country only once.

**Conclusion:** `COUNT(*)` counts rows, `COUNT(column)` counts non-empty values, and `COUNT(DISTINCT column)` counts unique non-empty values. Therefore, the three numbers are different: 59 ≥ 24 and 59 ≥ 10.

## Through the Eyes of an Attacker

- One of the most common vulnerabilities in SQL is SQL injection. It occurs when user input is concatenated with the query text and is not escaped or is escaped incorrectly. A quotation mark in the input closes the string, and the DBMS interprets everything that follows it not as text, but as code. The data is turned into commands.
- To avoid this, you need to restrict user input and minimize opportunities for malicious code by validating and filtering input data.
- Escaping itself (doubling apostrophes) cannot be considered the best protection: it’s easy to forget or bypass, and bypassing escaping is one of the techniques used in SQL injection itself. The most reliable methods are parameterized queries (where the value is passed separately from the query text, `?`) and granting the application account the minimum necessary privileges.
- Comments `--` and `/* ... */` allow the tail of the query to be truncated. Detailed error messages are also a security leak: they reveal a portion of the query to an attacker and provide insight into how the DBMS is structured.
- Live demonstration on a local database: [`demo/injection_demo.py`](../demo/injection_demo.py). It demonstrates a normal input, an error caused by a single quote, an injection of `x' OR '1'='1` (returns all 275 artists), and the same attack on a parameterized query (0 rows). Run from the project folder: `python3 demo/injection_demo.py`.
- All of this should only be tested on your own training environments or with the system owner’s permission.

## Self-check questions

**1. How does `WHERE` differ from `HAVING`? Can you use `COUNT()` in the `WHERE` clause, and why?**
`WHERE` is applied to the rows themselves, while `HAVING` is applied to the groups formed by `GROUP BY`. You cannot write `COUNT()` in the `WHERE` clause (SQLite returns the error `misuse of aggregate function COUNT()`) due to the order of execution: `WHERE` runs before `GROUP BY`, but `COUNT` counts by groups—that is, later. At the time `WHERE` is executed, the groups do not yet exist, so there is nothing to count. Therefore, conditions involving `COUNT`, `SUM`, or `AVG` must be written in the `HAVING` clause, for example, `HAVING COUNT(*) > 5`.

**2. Why doesn’t `WHERE Company = NULL` return any rows?**
This isn’t an error: the query will execute, but it will return something other than what we expect—0 rows. `NULL` represents an unknown value, so `= NULL` means “equal to an unknown value.” Such a comparison does not yield “yes” or “no,” but rather “unknown” again, and `WHERE` only filters out rows where the condition is true. `IS NULL` is a separate condition that checks whether a cell contains a value or is empty. `WHERE Company IS NULL` finds 49 customers without a company. In other words, `= NULL` and `IS NULL` are completely different things, and only `IS NULL` is suitable for finding empty values (or `IS NOT NULL` for non-empty ones).

**3. How does `COUNT(*)` differ from `COUNT(column)`?**
`COUNT(*)` counts all rows in the table as a whole and does not look at the values in the columns, so rows with `NULL` are also included in the count. `COUNT(column)` looks at a specific column and skips rows where that column is `NULL`. In `Customer`: `COUNT(*)` = 59, `COUNT(Company)` = 10 (see Exercise 10 above for more details). Therefore, if it matters whether a value is present or not, you should count based on a specific column. And you can find out how many rows contain `NULL` by calculating the difference: `COUNT(*) - COUNT(Company)` = 49.

**4. What does `SELECT NULL + 1;` return, and why?**
It returns `NULL`—“nothing”—and no error occurs. At first, I thought that `NULL` was 0 or `false`, just as in Python, where `False` equals 0. But `NULL` is neither 0 nor 1; it is an unknown value. An unknown number plus 1 is also an unknown number, so the result is `NULL`. Any arithmetic operation involving `NULL` returns `NULL`. A similar example in Python is `None + 1`, but in this case, Python throws an error (`TypeError`), while SQL simply returns `NULL`.

**5. In what order does the DBMS logically execute the parts of a query?**
`FROM` → `WHERE` → `GROUP BY` → `HAVING` → `SELECT` → `DISTINCT` → `ORDER BY` → `LIMIT` / `OFFSET`. First, rows are retrieved from the table, filtered, grouped, and the groups are filtered; only then are columns selected, duplicates removed, and the result sorted and truncated. Here’s an interesting paradox: `SELECT` is written first in the query, but it’s executed almost at the very end—after `WHERE`, `GROUP BY`, and `HAVING`. That’s why you can use `COUNT` in `SELECT` and `HAVING`, but not in `WHERE`.
