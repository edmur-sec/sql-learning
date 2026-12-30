#код намеренно уязвим и только для локального стенда.
import sqlite3

con = sqlite3.connect('data/tracker_vulnerable.db')
cur = con.cursor()
con.execute('PRAGMA foreign_keys = ON;')


def login(username, password):
    query = f"SELECT * FROM Users WHERE username = '{username}' AND password = '{password}'"
    try:
        return con.execute(query).fetchone()
    except sqlite3.Error as e:
        print(e)
        print(query)
        return None



def find_user(Username):
    return con.execute('SELECT * FROM Users WHERE Username = ?', (Username,)).fetchone()


def search_challenges(term):
    pattern = f"%{term}%"
    query = f"SELECT id, title FROM Challenges WHERE title LIKE '{pattern}'"
    try:
        return con.execute(query).fetchall()
    except sqlite3.Error as e:
        print(e)
        print(query)
        return []



def add_solve(UserId, Challengeid, Minutes, Note):
    with con:
        con.execute(
            "INSERT INTO Solves (UserId, Challengeid, SolvedAt, Minutes, Note) "
            "VALUES (?, ?, date('now'), ?, ?)",
            (UserId, Challengeid, Minutes, Note),
        )


def stats():
    return con.execute("SELECT platforms.name, COUNT(*) AS Solved " \
    "FROM Solves JOIN Challenges ON Solves.ChallengeId = Challenges.id  " \
    "JOIN Platforms ON Platforms.id = challenges.platformID" \
    " GROUP BY PlatformID;"
    ).fetchall()


usernm = input('Please enter your username: ')
passwd = input('Please Enter your password: ')


user = login(usernm, passwd)

if user is None:
    print("Wrong password or User does not exist")
    exit()
else:
    print(f"Hello {user[1]}, your status is {user[3]}")

while True:
    print("\n1 — найти задание\n2 — добавить решение\n3 — статистика\n0 — выход")
    choice = (input("Выбор: "))

    if choice == "1":
        word = input("Часть названия: ")
        for Challenge_id, title in search_challenges(word):
            print(Challenge_id, title)
    elif choice == "2":
        logn = input("Enter Your login: ")
        user = find_user(logn)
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

