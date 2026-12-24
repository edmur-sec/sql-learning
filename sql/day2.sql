-- День 2: запросы к базе Chinook
-- Запуск из папки проекта:  sqlite3 data/chinook.db < sql/day2.sql
-- Каждый запрос заканчивается точкой с запятой ;

-- Настройки вывода: названия столбцов и ровные колонки
.headers on
.mode column


-- 1. Длительность треков в минутах, округлённая до двух знаков (псевдоним minutes);
--    десять самых длинных.
.print "\n=== 1. Десять самых длинных треков в минутах ==="
SELECT ROUND(Milliseconds / 60000.0, 2) AS Minutes FROM Track ORDER BY Minutes DESC LIMIT 10;


-- 2. Имя клиента одной строкой в формате «Фамилия, Имя».
.print "\n=== 2. Имя клиента: «Фамилия, Имя» ==="
SELECT LastName ||', '||  FirstName AS FullName FROM Customer;


-- 3. Сколько клиентов указали компанию (Company) и сколько нет.
--    Два отдельных числа.
.print "\n=== 3. Клиенты с компанией и без ==="
SELECT Count(Company) AS WithCompany , Count(*) - Count(Company) AS WithoutCompany FROM Customer;


-- 4. Сколько треков без композитора (Composer)?
.print "\n=== 4. Треки без композитора ==="
SELECT COUNT(TrackID) AS TrackWithoutComposer FROM Track WHERE Composer IS NULL;


-- 5. Одной строкой: число треков, общая длительность в часах,
--    средняя цена трека.
.print "\n=== 5. Сводка по трекам ==="
SELECT'TracksTotal '|| COUNT(TrackID)||' Hours '|| ROUND(SUM(Milliseconds / 60000.0 / 60.0), 2) ||' Price '|| ROUND(AVG(UnitPrice), 2) AS TotalTrackHoursPrice FROM Track;


-- 6. Сколько треков в каждом жанре (пока по GenreId; названия жанров
--    подтянем завтра через JOIN). По убыванию.
.print "\n=== 6. Треки по жанрам (GenreId) ==="
SELECT Genre.Name, Count(track.genreId) AS TotalTracksINType FROM Track JOIN Genre ON Track.GenreId = Genre.GenreId GROUP BY genre.GenreID ORDER BY TotalTracksINType DESC;


-- 7. Страны с выручкой больше 100 (Invoice.BillingCountry, сумма Total),
--    по убыванию выручки.
.print "\n=== 7. Страны с выручкой больше 100 ==="
SELECT BillingCountry, sum(total) AS TotalPayment FROM Invoice GROUP BY BillingCountry HAVING TotalPayment > 100 ORDER BY TotalPayment DESC;


-- 8. Средний чек по странам — только для стран, где больше 10 счетов.
.print "\n=== 8. Средний чек по странам ==="
SELECT BillingCountry, ROUND(AVG(total), 2) AS AvgBill FROM Invoice GROUP BY BillingCountry HAVING Count(total) > 10;


-- 9. Разделить треки через CASE на «короткие» (до 3 минут), «средние» (3–6)
--    и «длинные» (больше 6). Сколько в каждой категории.
.print "\n=== 9. Категории треков по длительности ==="
-- [HARD] Самое сложное задание дня: CASE ещё не проходил, решено пробами и ошибками.
SELECT COUNT(*) AS total, CASE WHEN Milliseconds / 60000.0 < 3 THEN 'Short' WHEN Milliseconds / 60000.0 >= 3 AND Milliseconds / 60000.0 <= 6 THEN 'Middle' ELSE 'Long' END AS Category FROM Track GROUP BY category;


-- 10. Сравнить в Customer три числа: COUNT(*), COUNT(Company) и
--    COUNT(DISTINCT Country). Объяснение — в notes/day2.md.
.print "\n=== 10. COUNT(*), COUNT(Company), COUNT(DISTINCT Country) ==="
-- COUNT(*) считает все строки таблицы (всех клиентов).
-- COUNT(Company) считает только непустые значения в столбце Company (NULL пропускает).
-- COUNT(DISTINCT Country) считает только уникальные страны, без повторов.
SELECT count(*), count(Company), Count(DISTINCT Country) FROM Customer;


-- ============================================================
-- Глазами атакующего (учебная база, локально)
-- ============================================================

-- А. Исполнители с апострофом в имени: внутри шаблона LIKE апостроф удваивается.
.print "\n=== А. Исполнители с апострофом в имени ==="
SELECT Name FROM Artist WHERE Name LIKE '%''%';


-- Б. Одна кавычка ломает строку. Запрос ниже закомментирован: в этом файле
--    он оборвал бы разбор остальных запросов. Запускай его вручную:
--      sqlite3 data/chinook.db "SELECT Name FROM Artist WHERE Name LIKE '%'%';"
--    Ошибка: unrecognized token: "';"  (парсер видит строку '%', потом лишний %,
--    потом незакрытую кавычку: данные вышли за пределы строки и стали кодом).
--    Ошибка показывает кусок запроса и место сбоя: это тоже утечка.
-- SELECT Name FROM Artist WHERE Name LIKE '%'%';


-- В. Комментарий -- отрезает всё до конца строки: условие AND 1=0 не выполняется.
.print "\n=== В. Комментарий -- отрезает хвост запроса ==="
-- (точку с запятой пришлось перенести на новую строку: иначе -- закомментировал бы и её)
SELECT COUNT(*) AS n FROM Artist WHERE Name = 'AC/DC' -- AND 1=0
;


-- Г. Блочный комментарий /* ... */ можно вставить в середину запроса.
.print "\n=== Г. Блочный комментарий /* ... */ ==="
SELECT COUNT(*) /* этот текст SQL игнорирует */ AS n FROM Artist;
