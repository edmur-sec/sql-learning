import sqlite3

import logging

import hashlib

import secrets

import hmac

def hash_password(password, salt):
    return hashlib.pbkdf2_hmac('sha256', password.encode(), salt, 600_000)


def register(username, password, role='user'):
    salt = secrets.token_bytes(16)
    password_hash = hash_password(password, salt)
    with con:
        con.execute(
            "INSERT INTO Users (Username, PasswordHash, Salt, Role) VALUES (?, ?, ?, ?)",
            (username, password_hash, salt, role),
        )


logging.basicConfig(filename='data/tracker.log', level=logging.ERROR)

con = sqlite3.connect('data/tracker.db')
cur = con.cursor()
con.execute('PRAGMA foreign_keys = ON;')


def login(username, password):
    query = "SELECT * FROM Users WHERE username = ?"
    try:
        user = con.execute(query, (username,)).fetchone()      # шаги 1 и 2
    except sqlite3.Error:
        logging.exception("Ошибка при входе, запрос: %s", query)
        print("Что-то пошло не так, попробуйте позже")
        return None

    if user is None:            # такого имени нет
        return None

    password_hash = hash_password(password, user[3])        
    if hmac.compare_digest(password_hash, user[2]):           
        return user             # совпало, пускаем
    return None                 # не совпало

def find_user(Username):
    return con.execute('SELECT * FROM Users WHERE Username = ?', (Username,)).fetchone()


def search_challenges(term):
    pattern = f"%{term}%"
    query = "SELECT id, title FROM Challenges WHERE title LIKE ?"
    try:
        return con.execute(query,(pattern,)).fetchall()
    except sqlite3.Error:
        logging.exception("Ошибка при поиске, запрос: %s", query)
        print("Что-то пошло не так, попробуйте позже") 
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


while True:
    print("\n1 — Login\n2 — Create account")
    choice1 = input('Enter a number: ')
    if choice1 == '1':
        usernm = input('Please enter your username: ')
        passwd = input('Please Enter your password: ')
        break
    elif choice1 == '2':
        try:
            usn1 = input('Enter your Username: ')
            psw1 = input('Enter your password: ')
            register(usn1, psw1)
            print('Account created')
        except sqlite3.IntegrityError:
            print('Username is already taken!')
    else:
        print("Нет такого пункта")


user = login(usernm, passwd)

if user is None:
    print("Wrong password or User does not exist")
    exit()
else:
    print(f"Hello {user[1]}, your status is {user[4]}")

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

