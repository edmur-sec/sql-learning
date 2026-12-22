-- День 1: запросы к базе Chinook
-- Запуск из папки проекта:  sqlite3 data/chinook.db < sql/day1.sql
-- Каждый запрос заканчивается точкой с запятой ;

-- Настройки вывода: названия столбцов и ровные колонки
.headers on
.mode column


-- 2. Первые 10 исполнителей из Artist.
.print "\n=== 2. Первые 10 исполнителей ==="
SELECT Name FROM Artist LIMIT 10;


-- 3. Имя, фамилия и город клиентов из Бразилии.
.print "\n=== 3. Клиенты из Бразилии ==="
SELECT FirstName, LastName, City FROM Customer WHERE Country = 'Brazil';


-- 4. Страны клиентов без повторов, по алфавиту.
.print "\n=== 4. Страны клиентов ==="
SELECT DISTINCT Country FROM Customer ORDER BY Country ASC;


-- 5. Пять самых длинных треков: название и длительность в миллисекундах.
.print "\n=== 5. Пять самых длинных треков ==="
SELECT Name, Milliseconds FROM Track ORDER BY Milliseconds DESC LIMIT 5;


-- 6. Треки дороже 0,99: название и цена, сначала самые дорогие,
--    при равной цене — по алфавиту.
.print "\n=== 6. Треки дороже 0,99 ==="
SELECT Name, UnitPrice FROM Track WHERE UnitPrice > 0.99 ORDER BY UnitPrice DESC, Name ASC;


-- 7. Клиенты из США и Канады: страна, город, фамилия;
--    сортировка по стране, внутри — по городу.
.print "\n=== 7. Клиенты из США и Канады ==="
SELECT Country, City, LastName FROM Customer WHERE Country = 'USA' OR Country = 'Canada' ORDER BY Country ASC, City ASC;


-- 8. Счета (Invoice) с суммой от 10 до 20 включительно, по убыванию суммы.
.print "\n=== 8. Счета от 10 до 20 ==="
SELECT * FROM Invoice WHERE Total >= 10 AND Total <= 20 ORDER BY Total DESC;


-- 9. Вторая «страница» исполнителей: строки с 11-й по 20-ю.
.print "\n=== 9. Исполнители 11–20 ==="
SELECT Name FROM Artist LIMIT 10 OFFSET 10;


-- 10. Треки, в названии которых встречается слово Love.
.print "\n=== 10. Треки со словом Love ==="
SELECT * FROM Track WHERE Name LIKE '%Love%';
