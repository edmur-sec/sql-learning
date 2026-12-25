-- День 3: запросы к базе Chinook (JOIN, подзапросы, UNION)
-- Запуск из папки проекта:  sqlite3 data/chinook.db < sql/day3.sql
-- Каждый запрос заканчивается точкой с запятой ;
-- В скобках у каждого задания — контрольное число (сколько строк или какое значение должно получиться).

-- Настройки вывода: названия столбцов и ровные колонки
.headers on
.mode column


-- 1. Альбомы с именами исполнителей, по исполнителю.
--    Контроль: 347 строк.
.print "\n=== 1. Альбомы с исполнителями ==="
SELECT title, name FROM Album JOIN Artist ON album.artistID = Artist.ArtistID ORDER BY name;


-- 2. Число треков в каждом жанре, теперь с названием жанра.
--    Контроль: лидер — Rock, 1297.
.print "\n=== 2. Треки по жанрам (с названием жанра) ==="
SELECT Genre.name, count(track.GenreID) FROM Track JOIN genre ON track.genreid = Genre.genreid GROUP BY track.genreid ORDER by Count(track.genreID) DESC ;


-- 3. Исполнители без единого альбома.
--    Контроль: 71 строка.
.print "\n=== 3. Исполнители без альбомов ==="
SELECT name FROM Album RIGHT JOIN Artist ON album.artistID = Artist.ArtistID WHERE title is NULL;


-- 4. Треки, которые ни разу не покупали.
--    Контроль: 1519 строк.
.print "\n=== 4. Треки, которые ни разу не покупали ==="
SELECT track.name FROM invoiceline RIGHT JOIN track ON track.trackid = invoiceline.Trackid WHERE invoiceline.invoiceid is null ;


-- 5. Топ-5 клиентов по сумме покупок: имя, фамилия, сумма.
--    Контроль: первая — Helena Holý, 49,62.
.print "\n=== 5. Топ-5 клиентов по сумме покупок ==="
-- Не забыть DESC: без него ORDER BY сортирует по возрастанию, и LIMIT 5 берёт самых «бедных» клиентов.
SELECT Customer.firstname, customer.lastname, sum(Invoiceline.Unitprice) FROM Customer JOIN invoice ON customer.CustomerId = Invoice.customerID JOIN Invoiceline ON invoiceline.invoiceid = invoice.invoiceid GROUP BY Customer.Customerid ORDER BY sum(invoiceline.Unitprice) DESC  LIMIT 5;


-- 6. Каждый сотрудник и его начальник в одной строке,
--    включая того, у кого начальника нет.
--    Контроль: 8 строк.
.print "\n=== 6. Сотрудники и их начальники ==="
-- Self-join: Employee берётся дважды (e — сотрудник, b — его начальник).
-- LEFT JOIN нужен, чтобы не потерять сотрудника без начальника (у него ReportsTo = NULL).
SELECT e.FirstName, e.LastName, b.FirstName AS BOSS_NAME, b.LastName AS BOSS_SURNAME
FROM Employee AS e LEFT JOIN Employee AS b ON b.EmployeeID = e.ReportsTO;


-- 7. Для каждого менеджера поддержки (Customer.SupportRepId) — число его
--    клиентов и их общая выручка.
--    Контроль: 3 строки; у Jane Peacock 21 клиент.
.print "\n=== 7. Менеджеры поддержки: клиенты и выручка ==="
-- Цепочка JOIN: каждая таблица связывается с предыдущей (Customer -> Invoice -> InvoiceLine).
-- После соединения у клиента много строк (по одной на купленную позицию), поэтому
-- клиентов считаем через COUNT(DISTINCT CustomerId), а не COUNT(*).
SELECT employee.firstname, employee.lastname, Count(DISTINCT customer.customerID) AS TotalCustomers, sum(Invoiceline.Unitprice) from Customer JOIN employee ON employee.EmployeeId = customer.supportREPID  JOIN invoice ON customer.CustomerId = Invoice.customerID JOIN invoiceline ON  invoiceline.invoiceId = Invoice.invoiceid     Group By customer.supportREPid;


-- 8. Треки дороже средней цены — через подзапрос.
--    Контроль: 213 строк.
.print "\n=== 8. Треки дороже средней цены ==="
-- Внутренний запрос считает одно число (среднюю цену), внешний сравнивает с ним цену каждого трека.
SELECT name FROM track WHERE UnitPrice > (SELECT AVG(unitprice) FROM track);


-- 9. Сколько разных клиентов хоть раз покупали джаз?
--    Понадобятся пять таблиц.
--    Контроль: 32.
.print "\n=== 9. Клиенты, покупавшие джаз ==="
-- Цепочка из пяти таблиц: Genre -> Track -> InvoiceLine -> Invoice -> Customer.
-- Один клиент мог купить много джазовых треков и попадает в результат соединения много раз,
-- поэтому разных клиентов считаем через COUNT(DISTINCT ...).
SELECT COUNT(DISTINCT Customer.customerID) AS UnicJazzBuyers FROM Track JOIN genre ON track.genreid = Genre.genreid JOIN Invoiceline ON  Invoiceline.trackid = track.trackid JOIN Invoice ON Invoiceline.invoiceId = invoice.invoiceId JOIN Customer ON Customer.customerID = invoice.customerId  WHERE Genre.name = 'Jazz';


-- 10. Города клиентов и сотрудников одним списком: сравнить UNION и UNION ALL.
--     Контроль: UNION — 55 строк, UNION ALL — 67 строк.
--     Объяснение разницы — в notes/day3.md.
-- UNION убирает дубликаты: каждый город остаётся один раз.
-- UNION ALL добавляет все строки, включая дубликаты, поэтому некоторые города
-- (например, Calgary) повторяются по несколько раз.
.print "\n=== 10а. Города клиентов и сотрудников: UNION ==="
SELECT City from Customer UNION SELECT City from Employee;

.print "\n=== 10б. Города клиентов и сотрудников: UNION ALL ==="
SELECT City from Customer UNION ALL  SELECT City from Employee;
