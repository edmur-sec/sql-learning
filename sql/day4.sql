-- День 4: транзакции и внешние ключи (эксперименты на копии Chinook)
-- Запуск из папки проекта (каждый раз на свежей копии):
--   cp data/chinook.db data/play.db
--   sqlite3 data/play.db < sql/day4.sql
-- В задании 2 две ошибки FOREIGN KEY constraint failed ожидаемы.
-- Запросы к своей базе лежат в sql/queries.sql.

-- Настройки вывода: названия столбцов и ровные колонки
.headers on
.mode column


-- 1. Удаление исполнителя без проверки ключей.
--    Контроль: 2 альбома-«сироты», после ROLLBACK их по-прежнему 2.
.print "\n=== 1. Удаление без проверки ключей ==="
PRAGMA foreign_keys = OFF;
BEGIN;
DELETE FROM Artist WHERE ArtistId = 1;
SELECT COUNT(AlbumId) FROM Album WHERE ArtistId = 1;
DELETE FROM Album WHERE ArtistId = 1;
SELECT COUNT(AlbumId) FROM Album WHERE ArtistId = 1;
ROLLBACK;
SELECT COUNT(AlbumId) FROM Album WHERE ArtistId = 1;


-- 2. То же с проверкой ключей.
--    Контроль: обе команды DELETE завершаются ошибкой.
.print "\n=== 2. Удаление с проверкой ключей ==="
PRAGMA foreign_keys = ON;
BEGIN;
DELETE FROM Album WHERE ArtistId = 1;
DELETE FROM Artist WHERE ArtistId = 1;
SELECT * FROM Artist WHERE ArtistId = 1;
ROLLBACK;


-- 3. Цены джазовых треков +10% и откат.
--    Контроль: 130 треков, сумма 128.7 -> 141.57 -> 128.7.
.print "\n=== 3. Джазовые треки +10% ==="
SELECT COUNT(*), ROUND(SUM(UnitPrice), 2) FROM Track
WHERE GenreId = (SELECT GenreId FROM Genre WHERE Name = 'Jazz');
BEGIN;
UPDATE Track SET UnitPrice = UnitPrice + (UnitPrice * 10 / 100)
WHERE TrackId IN (SELECT TrackId FROM Track
                  WHERE GenreId = (SELECT GenreId FROM Genre WHERE Name = 'Jazz'));
SELECT COUNT(*), ROUND(SUM(UnitPrice), 2) FROM Track
WHERE GenreId = (SELECT GenreId FROM Genre WHERE Name = 'Jazz');
ROLLBACK;
SELECT COUNT(*), ROUND(SUM(UnitPrice), 2) FROM Track
WHERE GenreId = (SELECT GenreId FROM Genre WHERE Name = 'Jazz');


-- 4. Новый исполнитель и альбом.
--    Контроль: AlbumId 348, ArtistId 276.
.print "\n=== 4. Новый исполнитель и альбом ==="
BEGIN;
INSERT INTO Artist (Name) VALUES ('DDT');
INSERT INTO Album (Title, ArtistId)
VALUES ('Garbage', (SELECT ArtistId FROM Artist WHERE Name = 'DDT'));
SELECT * FROM Album
WHERE ArtistId = (SELECT ArtistId FROM Artist WHERE Name = 'DDT');
COMMIT;
