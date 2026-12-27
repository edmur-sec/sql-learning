import sqlite3

new_con = sqlite3.connect('tutorial.db')
new_cur = new_con.cursor()

res = new_cur.execute("SELECT title, year FROM Movies ORDER BY year ASC LIMIT 1;")
title, year = res.fetchone()

print(f'The oldest Movie from my table called {title}. And it was released in {year} year.')
res2 = new_cur.execute('UPDATE Movies SET year = 1985 WHERE id = 4;')
res3 = new_cur.execute('UPDATE Movies SET year = 1990 WHERE id = 5;')
res4 = new_cur.execute('UPDATE Movies SET year = 2006 WHERE id = 6;')
new_cur.execute('UPDATE Movies SET year = 1985 WHERE id = 4;')
print(new_cur.rowcount) 

new_con.commit()
new_con.close()