# SQL Week Retrospective

December 22–31, 2026

The first task of the week sounded simple: print ten artists from a sample database. I did not get it right on the first try. Nine days later I solved thirty HackerRank problems in a row, each on the first submission, and got the SQL (Basic) certificate the same day. Between those two points I designed my own database, wrote a Python program for it, broke that program myself, fixed it, and described it all in a report.

It was not an easy week. I got stuck almost every day, sometimes for an hour or longer, and I got angry and tired. But in the end I got past every one of those places. Here I go through everything in order: what I did, where it was hard, how I got out, and what I take with me.

## The week in numbers

| What | How much |
|---|---|
| Days | 10 in a row, December 22–31 |
| Time | about 47 hours by my tracker, some of the minutes are approximate |
| Solves recorded in the tracker | 99 |
| Exercises on the Chinook database | 30 over days 1–3 |
| My own database | 4 tables and 8 statistics queries |
| PortSwigger | 9 labs: 2 Apprentice and 7 Practitioner |
| HTB Academy | 15 of 17 sections of the SQL Injection Fundamentals module |
| HackerRank | 30 problems, a silver badge, the SQL (Basic) certificate |
| Quiz on the whole week | 20 correct answers out of 20 |
| Vulnerabilities in my own program | 4 reproduced, 4 fixed |
| GitHub | 11 commits over days 1–7 |

The 99 records break down like this: HackerRank 31, SQLBolt 20, my own exercises 15, HTB Academy 15, PortSwigger 9, SQLZoo 6, SQL Academy 2, and the SQL Murder Mystery.

## Why the week took ten days

The plan, including a spare day, was eight days, from December 22 to 29. It turned out to be ten.

| Day | Topic | Planned | Actual |
|---|---|---|---|
| 1 | First queries | Dec 22 | Dec 22 |
| 2 | Aggregates, grouping, `CASE` | Dec 23 | Dec 23–24 |
| 3 | `JOIN`, subqueries, `UNION` | Dec 24 | Dec 25 |
| 4 | My own database | Dec 25 | Dec 26 |
| 5 | Python and PostgreSQL | Dec 26 | Dec 27 |
| 6 | SQL injection | Dec 27 | Dec 28–30 |
| 7 | "Break your own database" | Dec 28 | Dec 30 |
| 8 | Self-check and certificate | Dec 29 | Dec 31 |

The plan slipped by a day at the very beginning: the practice for day 2 moved to December 24. From day 3 to day 5 I kept an even pace. But SQL injection took three days instead of one: theory on December 28, the labs and HTB Academy on December 29, and the defenses on December 30.

The reason is simple: I took on more than was planned. The plan gave PortSwigger one hour and five labs, three of them required. I solved nine, and the last two alone took more than two and a half hours. I won back part of the delay on December 30, when I closed the rest of day 6 and all of day 7.

## Where I started

Before SQL I had Linux, networking, the basics of Python, and a web week: Bandit up to level 20, the first Natas levels, and my own login page, which I broke and described in a report. I started SQL from the very basics: what a table, a key, and a query are.

## Day by day

### Day 1, December 22. First queries

I went through all 11 Chinook tables, did the first SQLBolt lessons and SQLZoo topics, wrote nine queries, and pushed the first commit. Notes: [day1.en.md](day1.en.md).

Where I got stuck:

- **The very first query.** I had a number after `ORDER BY`, and SQL read it as a column number. I needed `LIMIT`.
- **Sorting by two columns.** I was looking for something like `if` and `else`, but two columns separated by a comma were enough.
- **Customers from the USA and Canada.** Neither a comma nor `OR` worked. It turned out that `OR` needs a full condition on both sides.
- **Invoices without a number.** I printed only the totals and got a long row of almost identical numbers. The query was correct, but it was no use.
- **Git.** The commit would not go through until an author was set. Then the repository looked empty, although everything was already there.

Main takeaway: in Python I write out the steps myself, while in SQL I describe the result and the database chooses the steps.

### Day 2, December 23–24. Aggregates, grouping, and `CASE`

On December 23 I went through SQLBolt lessons. On December 24 I wrote ten queries for Chinook and looked at SQL through the eyes of an attacker for the first time. Notes: [day2.en.md](day2.en.md).

Where I got stuck:

- **Division.** The database divided an integer by an integer and dropped the fraction: 88.0 minutes instead of 88.12. `60000.0` instead of `60000` fixed it.
- **Customers without a company.** Instead of two numbers I got one row per company. The way out was a difference, `COUNT(*) - COUNT(Company)`: 10 with a company and 49 without.
- **Length of the whole catalog.** I forgot `SUM`, and instead of 383 hours I got a tenth of an hour.
- **`WHERE` and `HAVING`.** I looked for single invoices over 100, but I had to add up the invoices for each country.
- **`CASE`.** The hardest part of the day. I had not studied this topic yet and worked it out on the way: four attempts in 24 minutes, and by the end I had run out of patience. The query did work, and in `sql/day2.sql` it is still marked `[HARD]`.
- **`NULL`.** I mixed up `= NULL` and `IS NULL`, and swapped `COUNT(*)` and `COUNT(column)`. I went back to my answers three times before I understood: `NULL` means "unknown", so `NULL + 1` is unknown too.

Main takeaway: a quote in an input field can turn text into a command. Back then it was only an idea, and five days later I tested it in practice.

### Day 3, December 25. `JOIN`, subqueries, and `UNION`

The first four queries matched the control values right away. The same day I finished the main SQL Academy course and solved the SQL Murder Mystery. Notes: [day3.en.md](day3.en.md).

Where I got stuck:

- **Top five customers.** The big query over three tables was correct, but it showed the people who had spent the least. One word was missing, `DESC`.
- **An employee and their manager.** I did not understand the idea itself: a table can be joined to itself. It worked on the third attempt.
- **Support representatives.** One of them came out with 911 customers instead of 21. There were three mistakes: a mixed-up join condition, counting rows instead of customers, and two columns inside `COUNT(DISTINCT ...)`. Also the third attempt.
- **Jazz buyers.** Five tables in one chain. By then I had been at SQL for eight hours, and my brain was melting. I was told the order of the tables, and a finished answer was already in the file, but I still completed my own query and got 32, the same as the control value.
- **The many-to-many relationship.** I could not explain it in my own words right away and got it on the second try.

Main takeaway: a long `JOIN` chain is not scary if you go from table to table by the keys.

### Day 4, December 26. My own database

From five in the evening until almost ten. First came experiments with transactions on a copy of Chinook, then my own database: four tables, the data, and eight statistics queries. Notes: [day4.en.md](day4.en.md).

Where I got stuck:

- **The wrong table, twice in a row.** I wanted to delete an artist but was deleting albums. Then I raised the prices in invoices that had already been sold instead of in the catalog. The database itself blocked the first one, and `ROLLBACK` undid the second.
- **The schema.** I did not know where to start. I kept forgetting semicolons and put `UNIQUE` on each column separately, which means that a person can solve only one challenge in their whole life. I needed a unique pair. After 43 minutes the schema was ready.
- **The data.** The file would not load because of one missing comma in the list of platforms. I got angry here too: the topic was clear, and I was stuck on a punctuation mark.
- **Eight queries in a row.** At first the list looked impossible, and I also misread the first query: I counted solves by category instead of by platform. Then I remembered how I had worked with Chinook: open the database, look at the tables, write a draft, and correct it by the answers. That is how I did all eight, and for the share of solved challenges I worked out the proportion myself.
- **Relationships in the diagram.** I decided that a challenge can have only one solve. In fact, every user can solve it.

Main takeaway: constraints in the schema protect the data from my own mistakes. The database rejected a duplicate username, the role `superuser`, and difficulty 7.

### Day 5, December 27. Python and PostgreSQL

I worked out how Python talks to SQLite, wrote `tracker.py`, moved the database to PostgreSQL, and did a lab on access rights. Notes: [day5.en.md](day5.en.md).

Where I got stuck:

- **Missing movies.** I added three, but only one showed up on the screen: `fetchone()` returns one row. They did not reach the file either, because there was no `commit()`.
- **The editor.** VS Code suddenly started erasing letters: I had switched on overwrite mode with the Insert key by accident. Later the program did not accept input, because it was running in a read-only window. It has nothing to do with SQL, but it cost me nerves.
- **The menu in `tracker.py`.** I got the indentation wrong, misunderstood `else` after `try`, and for a long time did not see why the program does not stop at a challenge that does not exist. It asks all the questions first and only then goes to the database.
- **Access rights.** While I was looking for the right command, I gave my own role superuser rights. I took them back, then confused the database name with the file name and granted rights to the wrong role. In the end the `tracker_ro` role could read the data and was refused any change.
- **Authentication and authorization.** I mixed them up in an answer. Now I remember it like this: the first asks "who are you", the second decides "what are you allowed to do".

Main takeaway: a placeholder keeps the injection out, and access rights limit the damage if someone gets in anyway. These are different layers of defense.

### Day 6, December 28–30. SQL injection

On December 28 I read the theory. On December 29 I solved nine PortSwigger labs and worked in HTB Academy. On December 30 I studied the OWASP defenses and checked every query in `tracker.py`. Report: [day6.en.md](day6.en.md).

The first seven labs took a little over an hour. Then the hardest part of the whole week began.

- **Burp Suite.** After the first installation the built-in browser would not open, and I had to install the program again. Then I spent a long time looking for the right tabs and settings.
- **Lab 8, 50 minutes.** The server answered with error 500 again and again. I was looking for the data in a PostgreSQL system table instead of the application's table, and I confused column names with what the columns contain. Once I saw the difference, I finished in a few minutes.
- **Lab 9, almost two hours.** A blind injection: no data and no error on the screen, only one phrase that sometimes appears and sometimes does not. First I did not understand where to put the query. Then I got lost in the quotes, then in the brute-force settings, and near the end the lab itself expired and every request started to fail. Seven mistakes, and I had to find each one separately. But in the argument about the quotes I was the one who was right: I counted them and showed that the hint was wrong. When the letters of the password started to open one after another, I felt like a hacker. A budget version of one, but still.
- **HTB Academy.** The MySQL client would not connect to the target. The MariaDB client did.
- **Words.** I called a placeholder "escaping". These are different things: escaping changes the input and pastes it into the query, while a placeholder passes the value separately.

Main takeaway: change one thing and check it right away. When there are several mistakes, there is no other way to see which one is in the way.

### Day 7, December 30. "Break your own database"

I made a vulnerable copy of the tracker, reproduced four vulnerabilities, fixed the main program, repeated the same attacks, and wrote a report in two languages. It took two and a half hours in total and tested the whole week at once. Notes: [day7.md](day7.md) (in Russian), report: [REPORT.md](../REPORT.md).

| Vulnerability | Severity | How I closed it |
|---|---|---|
| Login without a password | High | placeholders in the login query |
| Reading the users table through search | High | a placeholder in the search |
| Error text and the query on the screen | Medium | a general message for the user, details in the log |
| Plaintext passwords | High | a hash and a separate salt for each user |

Where I got stuck:

- **The start.** The first item took 40 minutes. By evening my head was not working, and I did not understand what the debug mode was for or what to compare the entered password with. Then it clicked: the query has already done the comparison, and the program only has to check whether a row was found. I had trouble with `try` too: at first it stood outside the function.
- **A scare about the data.** Before a dangerous experiment I renamed the database file and then decided that I had lost everything. The database was fine, it just had a different name.
- **Placeholders and the log.** First I put the query and the values into one variable. Then I wrote the error to the log incorrectly, and it came out on the screen again.
- **Hashing.** The hardest part of the fix. I had not written algorithms in Python before, so I took an example apart and rewrote it for my program. I swapped the hash and the salt, left an old `return` in the function, and by the end the code was already correct, but the database was still the old one.

Main takeaway: one defense is not enough. You need parameters in queries, hashes instead of passwords, and errors that tell the user nothing extra, all together.

### Day 8, December 31. Self-check

I took a quiz of 20 questions on all seven days and answered every one correctly. In a little over an hour I solved 30 problems on HackerRank, all on the first submission, and got a silver badge. The certification test took me 10 minutes out of 30, and the certificate came the same day. Then the whole week went into my tracker, and my own queries added it up.

## The hardest places

| Place | When | How long it took | What helped |
|---|---|---|---|
| Lab 9, blind injection | December 29 | 1 hour 50 minutes, 7 mistakes | changing one thing at a time |
| Password hashing and the new login | December 30 | about 50 minutes | going through an example line by line |
| Lab 8, finding the table with passwords | December 29 | 50 minutes | reading the schema instead of guessing names |
| The vulnerable copy, first item | December 30 | 40 minutes | seeing what the query has already done and what is left for the program |
| `CASE` without the theory | December 24 | 24 minutes, 4 attempts | fixing mistakes one by one |
| Five tables for jazz | December 25 | 4 attempts after eight hours of study | following the keys from table to table |

## What worked

- **Myself first, then a hint.** I wrote the queries, the schema, and `tracker.py` with my own hands, and Claude checked them and told me where to look for a mistake. I gave it the routine work: translations, formatting the notes, and long data inserts.
- **Control values.** On day 3 each exercise said how many rows should come out. You see at once whether a query is correct or just runs without an error.
- **Looking at the tables first.** Open the database, see the columns, write a draft, and only then refine it.
- **Working on a copy.** `BEGIN`, `ROLLBACK`, and a separate database file let me make mistakes calmly.
- **Explaining in my own words.** The self-check questions showed gaps that the queries did not: `NULL`, many-to-many, authentication, salt.
- **My own database instead of someone else's.** On Chinook I learned to write queries, and on my own database I understood what keys, constraints, and access rights are for.
- **Writing mistakes down.** They are in almost every day's notes, so I had something to build this retrospective from.

## What slowed me down

- **Several changes at once.** In `CASE` and in lab 9 one mistake hid another.
- **Punctuation.** A comma, a semicolon, or a quote stopped me more than once when the idea itself was right.
- **Careless reading.** I changed the wrong table, skipped an exercise on day 3, and in lab 9 searched for names that were given in the task.
- **Tools.** Burp Suite, VS Code, and the MySQL client took time, although they have nothing to do with SQL itself.
- **Tiredness.** After eight hours even a familiar chain stops coming together. It is better to stop earlier and come back with a fresh head.

## What I take into the Flask week

In the Flask week the `login` and `search_challenges` functions will become the `/login` and `/search` handlers, and the login page from `web-week1` will get a real server. I take with me:

1. Any value from a user goes into a query only through `?`, and column names and the sort direction come only from a whitelist.
2. A password is stored as a hash with its own salt.
3. The user sees a general message, and the details of the error go to the log.
4. The application connects to the database with the minimum rights it needs to work.
5. The server itself remembers who is logged in. In `tracker.py` this is still unfinished: when I add a solve, the program asks for the username again and accepts any existing one. This is an authorization bug, and I will close it first in Flask.
6. I change one thing at a time. If I am stuck for 20 minutes, I ask for a hint or take a break.
7. I leave one or two spare days in the plan.

## Where I ended up

| At the start | At the end |
|---|---|
| Could not print ten artists | Solved 30 problems on the first submission |
| Saw a foreign key in someone else's schema and guessed what it was | Designed my own database with keys, checks, and unique pairs |
| Wrote queries to one table | Join five tables in one query |
| Thought that filtering input protects against injection | Know that parameters are the base of the defense and input checks add to it |
| Knew injection only in words | Found and closed four vulnerabilities in my own program |
| Mixed up `= NULL` and `IS NULL`, `COUNT(*)` and `COUNT(column)` | Answered 20 questions on the whole week without a mistake |

It was a huge amount of work. Ten days in a row, thirty exercises on someone else's database, my own database and my own program, nine labs, an attack, a defense, a report, a quiz without a single mistake, and a certificate. There were many hard places, and I got through all of them. I wrote the word "victory" in the chats seven times this week. The hardest victory was lab 9.

## What is left

- Two HTB Academy sections: Writing Files and the final Skills Assessment. They were planned for January anyway.
- Nine more PortSwigger labs on SQL injection: 9 of 18 solved so far.
- The Natas levels on SQL injection.
- More practice with `CASE` and `GRANT`. Salt, iterations, authentication, and authorization were in the quiz, and I made no mistakes there.

The SQL week ends here. Next come a Python review and the PCEP exam, the Flask week, and web penetration testing. Linux, networking, Python, web, and SQL are already there. First the foundation, then the goal.

## Chats of the week

The week went through ten working chats with Claude, with 279 messages from me. The chat titles are translated.

| Dates | Chat | What it was about | My messages |
|---|---|---|---|
| Dec 22–27 | Chinook SQL queries | day 1 queries, questions for days 1 and 2, creating the repository | 31 |
| Dec 24 | Chinook SQL queries, day 2 | aggregates, `CASE`, the first injection demo | 32 |
| Dec 25 | Chinook SQL queries, day 3 | joins, subqueries, `UNION` | 26 |
| Dec 26 | Chinook database experiments | transactions, my own database, eight queries | 49 |
| Dec 27 | SQL_base.py: SQL queries through Python | first steps with `sqlite3` | 14 |
| Dec 27 | Tracker.py in read-only mode | why the program did not accept input | 2 |
| Dec 27 | Tracker.py with a database | `tracker.py`, PostgreSQL, roles and rights | 36 |
| Dec 29 | SQL injection: tools | Burp Suite, nine labs, the HTB Academy report | 42 |
| Dec 30 | Vulnerable tracker: attack and defense | the vulnerable copy, the fix, the re-check, the report | 40 |
| Dec 31 | SQL week test | self-check, certificate, tracker, retrospective | 7 |
