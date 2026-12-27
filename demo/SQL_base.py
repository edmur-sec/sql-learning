import sqlite3

con = sqlite3.connect('tutorial.db')

cur = con.cursor()

cur.execute('CREATE TABLE  IF NOT EXISTS Movies(Id INTEGER PRIMARY KEY, Title TEXT, Year INTEGER)')
 
res = cur.execute('SELECT name FROM sqlite_master;')
 
print(res.fetchone())

cur.execute("""INSERT OR IGNORE INTO MOVIES (Id, title, year)
VALUES (1, 'Rocky', 1976), 
(2, 'Rocky 2', 1979),
(3, 'Rocky 3', 1982)""")
con.commit()
res2 = cur.execute('SELECT * FROM Movies;')
print(res2.fetchall())

extradata = [(4, 'Rocky 4', 1990), (5, 'Rocky 5', 2000), (6, 'Rocky 6', 2050),
             ]

cur.executemany("INSERT OR IGNORE INTO Movies VALUES (?, ?, ?)", extradata)
con.commit()

for row in cur.execute("SELECT year, title, id FROM movies ORDER BY year DESC"):
    print(row)

con.close()