"""Учебная демонстрация SQL-инъекции на локальной базе Chinook.

Запуск из папки проекта:  python3 demo/injection_demo.py
Только для учебной базы. Пробовать это на чужих системах без разрешения нельзя.
"""
import sqlite3

conn = sqlite3.connect("data/chinook.db")


def vulnerable(user_input):
    # УЯЗВИМО: ввод пользователя склеивается с текстом запроса
    query = "SELECT Name FROM Artist WHERE Name = '" + user_input + "'"
    print("Запрос:", query)
    try:
        rows = conn.execute(query).fetchall()
        print("Строк найдено:", len(rows), rows[:3])
    except sqlite3.Error as e:
        print("ОШИБКА:", e)
    print()


def safe(user_input):
    # БЕЗОПАСНО: значение передаётся отдельно, ? никогда не станет кодом
    query = "SELECT Name FROM Artist WHERE Name = ?"
    rows = conn.execute(query, (user_input,)).fetchall()
    print("Запрос:", query, "| значение:", repr(user_input))
    print("Строк найдено:", len(rows), rows[:3])
    print()


print("=== 1. Обычный ввод ===")
vulnerable("AC/DC")

print("=== 2. Одна кавычка: ломает строку, ошибка ===")
vulnerable("AC/DC'")

print("=== 3. Инъекция: ввод становится кодом, возвращает всех ===")
vulnerable("x' OR '1'='1")

print("=== 4. Тот же злой ввод, но запрос параметризован ===")
safe("x' OR '1'='1")
