# Day 1 — Chinook database

Chinook is the database of an online music store: music catalog, customers, employees, and sales.

## What each of the 11 tables contains

- **Album** — albums: title and link to the artist (ArtistId).
- **Artist** — artists: number and name only.
- **Customer** — customers: name, contact information, address, and the support representative assigned to the customer.
- **Employee** — store employees: name, job title, date of birth and hire date, contact information, supervisor (ReportsTo).
- **Genre** — a lookup table of music genres.
- **Invoice** — invoices (purchases): customer, date, billing address, total amount.
- **InvoiceLine** — invoice lines: which track was purchased, at what price, and in what quantity.
- **MediaType** — a lookup table of file formats (MPEG, AAC, etc.).
- **Playlist** — playlists: number and name.
- **PlaylistTrack** — a mapping of "which tracks are in which playlist" (PlaylistId + TrackId pairs).
- **Track** — tracks: title, album, genre, format, composer, duration, size, and price.

## Track

Columns: TrackId, Name, AlbumId, MediaTypeId, GenreId, Composer, Milliseconds, Bytes, UnitPrice.

- Primary key (PRIMARY KEY): TrackId.
- Foreign keys (FOREIGN KEY): AlbumId → Album, GenreId → Genre, MediaTypeId → MediaType.

## Customer

Columns: CustomerId, FirstName, LastName, Company, Address, City, State, Country, PostalCode, Phone, Fax, Email, SupportRepId.

- Primary key: CustomerId.
- Foreign key: SupportRepId → Employee (EmployeeId), i.e., the customer's support representative.

## Terms

- **PRIMARY KEY** — a column that uniquely identifies a row; its values never repeat.
- **FOREIGN KEY** — a column that references the primary key of another table. It is not a separate piece of data, but rather an indication of where the value comes from.
- **CONSTRAINT** — a rule for the data in a table; a PRIMARY KEY is defined as such a constraint. It is not a column.

## Self-check questions

**1. How does a DBMS differ from a database?**
A database is the data itself, organized into tables (in our case, this is the `data/chinook.db` file). A DBMS (database management system) is a program that works with this data: it stores it, executes our commands (queries), and enforces rules such as keys. For example, SQLite is a DBMS, while Chinook is a database.

**2. Why does a table need a primary key?**
A primary key uniquely identifies each row in a table: its values never repeat and are never empty. It can be used to find exactly one specific row, and other tables reference it via a foreign key (for example, `Track.AlbumId` references `Album.AlbumId`).

**3. Why is SQL called declarative, and how does a query differ from a loop in Python?**
In Python, I would do everything manually: write a `for` loop over all the rows, put an `if` condition inside it (does the row match or not), add the matching ones to a list, and then sort them. In other words, I would describe *how* to get the result, step by step — this style is called imperative. In SQL, I describe *what* I want to get: "tracks where the price is greater than 0.99, sorted by price in descending order." The DBMS decides on its own how to go through the rows and in what order. That's why SQL is a declarative language: we declare the desired result rather than writing out the steps.

**4. In what order are SELECT, FROM, WHERE, ORDER BY, and LIMIT written?**
`SELECT` (what to select) → `FROM` (from which table) → `WHERE` (filter condition) → `ORDER BY` (how to sort) → `LIMIT` (how many rows to return). `OFFSET` may follow `LIMIT`.

**5. How does `LIMIT 10 OFFSET 10` differ from `LIMIT 10`?**
`LIMIT 10` returns the first 10 rows, from the 1st to the 10th. `OFFSET 10` first skips 10 rows, so `LIMIT 10 OFFSET 10` returns rows 11 through 20 — the second "page."
