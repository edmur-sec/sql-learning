# Day 3 — JOIN, Subqueries, and UNION

Today: joining tables (`INNER JOIN`, `LEFT JOIN`, joining a table to itself), subqueries, `UNION` and `UNION ALL`.
The queries are in `sql/day3.sql`.

## Notes

- **Exercise 5 (top 5 customers) — don’t forget what you were asked to sort by.** The big query with three tables, `JOIN`, and `GROUP BY` was written correctly, but it printed the wrong result: I forgot `DESC`. `ORDER BY` sorts in ascending order by default, so `LIMIT 5` took the five customers with the smallest total instead of the largest. One word fixed everything. The rule: “top,” “largest,” and “best” mean `ORDER BY ... DESC`, while “smallest” means ascending order. Before `LIMIT`, always check which end of the result you need, and compare the first row with the control value (here it is Helena Holý, 49.62).

- **Exercise 7 (support representatives) — three mistakes in one query.**
  1. **The `JOIN` chain.** Each table must be joined to the previous one, and `ON` can only use tables that have already been joined: `Customer` → `Invoice` (by `CustomerId`) → `InvoiceLine` (by `InvoiceId`). I kept mixing up the conditions and comparing a customer number with an invoice number.
  2. **`COUNT` counts rows, not customers.** After joining `Invoice` and `InvoiceLine`, each customer has many rows (one per purchased item), so `COUNT(customer.supportRepId)` returned 911 instead of 21. You need `COUNT(DISTINCT customer.CustomerId)`.
  3. **`COUNT(DISTINCT)` takes one column.** `COUNT(DISTINCT FirstName, LastName)` causes an error in SQLite. It’s better to count by the primary key: it uniquely identifies a customer, and two different people with the same first and last name won’t be merged.

  Check: the revenue of the three representatives (833.04 + 775.40 + 720.16) adds up to 2328.60, the total revenue of the store. This means the joins neither lost nor duplicated any rows.

- **Database schema via `sqlite_master`.** The query `SELECT * FROM sqlite_master;` shows all the tables and indexes in the database. The `sql` column in this output is truncated (`...`), so it’s better to view the full schema of a single table with `.schema Track` or `PRAGMA table_info(Track);`.
  - **The `IFK_...` indexes are on the foreign keys** that we used in `JOIN`: `Album.ArtistId`, `Customer.SupportRepId`, `Employee.ReportsTo`, `Invoice.CustomerId`, `InvoiceLine.InvoiceId` and `TrackId`, `Track.AlbumId`, `GenreId`, and `MediaTypeId`. An index speeds up searching for rows by such a column, which is why join chains like Exercise 9 run fast.
  - **`sqlite_autoindex_PlaylistTrack_1`** is an index that SQLite created on its own for the composite primary key (`PlaylistId`, `TrackId`).

## Exercise 10 — The difference between UNION and UNION ALL

| Expression | Result | What it does |
|---|---|---|
| `UNION` | 55 rows | combines the two lists and removes duplicates: each city stays once |
| `UNION ALL` | 67 rows | combines the two lists and keeps all rows, including duplicates |

**Explanation:**

- `UNION ALL` simply puts the two lists one after the other: 59 customer cities (one for each of the 59 customers) and 8 employee cities. In total, 59 + 8 = 67 rows. Cities repeat: the same city appears for several customers and for several employees (for example, Calgary appears in the list 5 times because 5 employees live there).
- `UNION` removes duplicates after combining, so each city stays in the list once. There are 55 distinct cities, and 67 − 55 = 12 rows are the repeats that `UNION` threw away.

**The rule for `UNION` and `UNION ALL`:** both `SELECT`s must return the same number of columns, and the columns are matched by position (the first with the first, the second with the second), not by name. The column names in the result are taken from the first `SELECT`. If the number of columns differs, SQLite returns an error:

```sql
SELECT City, Country FROM Customer UNION SELECT City FROM Employee;
-- Parse error: SELECTs to the left and right of UNION do not have the same number of result columns
```

You can fix it by removing the extra column on the left or adding the missing one on the right. If the right-hand table has no such column, `NULL` or a constant is put in its place:

```sql
SELECT City, Country FROM Customer UNION SELECT City, NULL FROM Employee;
```

**Conclusion:** `UNION` is needed when you want a list without repeats (for example, “in which cities are there any people connected to the store”). `UNION ALL` is needed when repeats matter or do not get in the way: it is faster because it does not spend time looking for duplicates.

## Terms

- **JOIN** — what connects different tables into a single result. It is written together with `ON`, which specifies which keys must match (usually a foreign key in one table and a primary key in the other) so that rows are joined accurately. A plain `JOIN` is the same as `INNER JOIN`: only rows that found a match are kept.
- **LEFT JOIN, RIGHT JOIN, FULL JOIN** — kinds of joins that keep rows without a match. `LEFT JOIN` takes all rows of the left table, `RIGHT JOIN` takes all rows of the right table, and `FULL JOIN` takes all rows from both. Where there is no match, the columns of the other table are filled with `NULL`. (In SQLite, `RIGHT JOIN` and `FULL JOIN` are available only from version 3.39.)
- **Self-join (joining a table to itself)** — the table is used twice under different aliases, and a column of one “copy” is compared with a column of the other. In Exercise 6, this is how an employee was matched with their boss: `Employee AS e LEFT JOIN Employee AS b ON b.EmployeeId = e.ReportsTo`.
- **Subquery** — a query inside another query that refines the main one. In Exercise 8, the inner query calculates the average price (`SELECT AVG(UnitPrice) FROM Track`), and the outer query compares each track’s price with it. A subquery simplifies the query because you don’t have to calculate the number separately and then paste it in by hand. There are different kinds of subqueries: those that return a single value (as here), a row, a column with a list of values, or a whole table.
- **UNION and UNION ALL** — combine rows from two (or more) `SELECT`s into a single result. `UNION` removes duplicates and keeps only unique rows, while `UNION ALL` keeps everything, including repeats. Condition: the same number of columns and compatible types (see Exercise 10 and question 4 for more details).

## Self-check questions

**1. How does `INNER JOIN` differ from `LEFT JOIN`? Where do the `NULL`s in a `LEFT JOIN` result come from?**
`INNER JOIN` keeps only the rows for which a match was found in both tables. Rows without a match are discarded. `LEFT JOIN` takes all rows of the left (first) table, and if there is no match in the right table, the columns of the right table are filled with `NULL`. This is where the `NULL`s in a `LEFT JOIN` result come from: they are not in the data itself, they appear in place of the missing match. An example from Exercise 6: Andrew Adams has no boss, so `INNER JOIN` would have lost this row, while `LEFT JOIN` kept it with `NULL` in the boss columns.

**2. How do you find rows that have no match in another table?**
Join the tables with `LEFT JOIN` (or `RIGHT JOIN`, where available) and add the condition `WHERE ... IS NULL` on a column of the right table that is never empty for a real match (usually its key). Then only the rows with no match remain. This is how Exercises 3 (artists without albums, 71) and 4 (tracks that were never purchased, 1519) are solved.

**3. How is the many-to-many relationship between playlists and tracks organized in Chinook?**
A many-to-many relationship means that one playlist contains many tracks, and one track can be in many playlists. This can’t be recorded directly with two columns, so there is a **junction table**, `PlaylistTrack`, between `Playlist` and `Track`. It has only two columns: `PlaylistId` (a reference to `Playlist`) and `TrackId` (a reference to `Track`), and its primary key is composite, made of this pair. Each row means “this track is in this playlist.” To get playlist names together with track names, you need two `JOIN`s through this junction table: `Playlist` → `PlaylistTrack` → `Track`. This is the same idea of keys and foreign keys as in the other joins.
In simple terms: a relationship through keys lets you match one value with several values from another table. But it is important not to confuse two kinds of relationships. “One-to-many” is when one value is linked to several, but each of those is linked back to only one (one artist has many albums, while an album has one artist: `Album.ArtistId`). “Many-to-many” is when the relationship goes both ways, and it needs a separate junction table, like `PlaylistTrack`.

**4. How does `UNION` differ from `UNION ALL`? What two conditions are needed for `UNION`?**
`UNION` combines the results of two `SELECT`s and removes duplicates, while `UNION ALL` keeps all rows without checking, so it can contain repeats (in Exercise 10: 55 and 67 rows). The conditions for `UNION`: first, both `SELECT`s have the same number of columns, and second, the data types in the columns are compatible by position. The columns are matched by order, not by name.

**5. Where does SQLite store the description of its tables? What is this place called in PostgreSQL and MySQL?**
In the system table `sqlite_master` (in newer versions it has a second name, `sqlite_schema`). The query `SELECT * FROM sqlite_master;` shows all the tables and indexes in the database. In PostgreSQL and MySQL, the equivalent is called `information_schema` (PostgreSQL also has the `pg_catalog` system catalog). The word `schema` in the name means the layout: it is a description of how the database is structured. It is worth knowing about these system tables for later too: in an SQL injection, this is exactly how an attacker finds out which tables and columns exist in the database (see “Through the Eyes of an Attacker” in Day 2).
