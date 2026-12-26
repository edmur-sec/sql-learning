# День 4 — транзакции, внешние ключи и своя база

Сегодня: транзакции (`BEGIN`, `COMMIT`, `ROLLBACK`), проверка внешних ключей и своя база для учёта обучения.
Эксперименты лежат в `sql/day4.sql`, проект — в `sql/schema.sql`, `sql/seed.sql` и `sql/queries.sql`.

Блок 3 (30 минут): эксперименты на копии базы Chinook. Оригинал `data/chinook.db` не меняется.

```bash
cp data/chinook.db data/play.db
sqlite3 data/play.db
```

## Задание 1 — удаление исполнителя без проверки ключей

Внутри `BEGIN;` … `ROLLBACK;` удалить исполнителя с `ArtistId = 1` без включённой проверки внешних ключей. До отката посчитать альбомы-«сироты» с этим `ArtistId` (их 2).

```sql
PRAGMA foreign_keys;                                  -- 0, проверка выключена
BEGIN;
DELETE FROM Artist WHERE ArtistId = 1;
SELECT COUNT(AlbumId) FROM Album WHERE ArtistId = 1;  -- 2, альбомы-«сироты»
DELETE FROM Album WHERE ArtistId = 1;                 -- дополнительная проверка
SELECT COUNT(AlbumId) FROM Album WHERE ArtistId = 1;  -- 0
ROLLBACK;
SELECT COUNT(AlbumId) FROM Album WHERE ArtistId = 1;  -- 2, всё вернулось
```

**Что я увидел.** Исполнитель пропал из таблицы `Artist`, но его альбомы остались в таблице `Album`: их `ArtistId = 1` указывает на строку, которой больше нет. Это и есть «сироты». База позволила так сделать, потому что проверка внешних ключей выключена, хотя сам `FOREIGN KEY` в схеме `Album` объявлен.

Затем я дополнительно удалил и сами альбомы и получил 0. Так как всё было внутри транзакции, начатой `BEGIN`, команда `ROLLBACK` отменила оба удаления.

**Дополнение.** При удалении альбомов появляются новые «сироты», уровнем ниже: на эти два альбома ссылаются 18 треков в `Track` (по `AlbumId`). Без проверки ключей база этому тоже не мешает.

## Задание 2 — то же с проверкой ключей

Повторить после `PRAGMA foreign_keys = ON;`. Должна появиться ошибка `FOREIGN KEY constraint failed`.

```sql
PRAGMA foreign_keys = ON;                    -- до BEGIN: внутри транзакции не действует
BEGIN;
DELETE FROM Album WHERE ArtistId = 1;        -- Error: FOREIGN KEY constraint failed
DELETE FROM Artist WHERE ArtistId = 1;       -- Error: FOREIGN KEY constraint failed
SELECT * FROM Artist WHERE ArtistId = 1;
ROLLBACK;
```

**Что я увидел.** Обе попытки удаления закончились ошибкой:

- исполнителя нельзя удалить, потому что на него ссылаются альбомы (`Album.ArtistId` → `Artist.ArtistId`);
- его альбомы нельзя удалить, потому что на них ссылаются треки (`Track.AlbumId` → `Album.AlbumId`).

**Почему.** Пока на строку ссылается внешний ключ другой таблицы, удалить эту строку-«родителя» нельзя: иначе появились бы «сироты». Связь объявлена в схеме всегда, а `PRAGMA foreign_keys = ON` включает её проверку. В задании 1 проверка была выключена, поэтому удаление прошло.

## Задание 3 — цены джазовых треков

В транзакции поднять на 10% цены всех джазовых треков, проверить результат, откатить и убедиться, что цены вернулись.

```sql
BEGIN;
UPDATE Track SET UnitPrice = UnitPrice + (UnitPrice * 10 / 100)
WHERE TrackId IN (SELECT TrackId FROM Track
                  WHERE GenreId = (SELECT GenreId FROM Genre WHERE Name = 'Jazz'));
-- проверка: у джазовых треков 1.089
ROLLBACK;
-- проверка: снова 0.99
```

| Джазовые треки (130 штук) | Цена трека | Сумма цен |
|---|---|---|
| до `UPDATE` | 0,99 | 128,70 |
| после `UPDATE` | 1,089 | 141,57 |
| после `ROLLBACK` | 0,99 | 128,70 |

**Ошибка и урок.** В первый раз я обновил `InvoiceLine.UnitPrice`, а не `Track.UnitPrice`. `Track` хранит текущую цену в каталоге, а `InvoiceLine` — цену, по которой трек уже продали. Историю продаж задним числом менять нельзя. `ROLLBACK` всё отменил. Перед `UPDATE` нужно проверить, в какой таблице лежит то, что меняется.

**Как записать короче.** `GenreId` есть прямо в `Track`, поэтому хватит одного подзапроса:

```sql
UPDATE Track SET UnitPrice = UnitPrice * 1.1
WHERE GenreId = (SELECT GenreId FROM Genre WHERE Name = 'Jazz');
```

## Задание 4 — новый исполнитель и альбом

Добавить нового исполнителя и альбом к нему. Какой `ArtistId` он получил и почему его не пришлось указывать?

```sql
BEGIN;
INSERT INTO Artist (Name) VALUES ('DDT');
INSERT INTO Album (Title, ArtistId)
VALUES ('Garbage', (SELECT ArtistId FROM Artist WHERE Name = 'DDT'));
SELECT * FROM Album
WHERE ArtistId = (SELECT ArtistId FROM Artist WHERE Name = 'DDT');  -- AlbumId 348, ArtistId 276
COMMIT;
```

Исполнитель получил `ArtistId = 276`, альбом — `AlbumId = 348`. После `COMMIT` изменения сохранились в `data/play.db`.

**Мои ошибки по дороге.**

- `VALUES(DDT)` без кавычек: SQLite принял `DDT` за название столбца. Строки пишутся в одинарных кавычках: `'DDT'`.
- `INSERT ... WHERE`: у `INSERT ... VALUES` нет `WHERE`, потому что он не ищет строки, а создаёт новую. Связь задаётся значением `ArtistId` в самих `VALUES`.

**Почему `ArtistId` не пришлось указывать.** База сама подставляет номер, это сделано для удобства: берёт самый большой существующий и прибавляет единицу. При желании номер можно задать вручную.

Так работает столбец с типом `INTEGER`, объявленный первичным ключом (`PRIMARY KEY`): в SQLite он становится псевдонимом внутреннего номера строки (`rowid`). Ключевое слово `AUTOINCREMENT` для этого не нужно. Без него номер удалённой последней строки может достаться новой. С `AlbumId` то же самое.

# Блок 4 (90 минут) — проект: база моего обучения

Схему пишу сам по требованиям ниже.

| Таблица | Что хранит | Что обязательно заложить |
|---|---|---|
| `users` | пользователи трекера | уникальный логин; пароль пока открытым текстом (намеренно); роль только `user` или `admin`, по умолчанию `user` |
| `platforms` | площадки: Bandit, Natas, HTB Academy, NetAcad, PortSwigger | уникальное название, адрес сайта |
| `challenges` | уровни, модули, курсы, лаборатории | внешний ключ на платформу; категория; сложность от 1 до 5 через `CHECK` |
| `solves` | кто что решил | внешние ключи на пользователя и задание; одно задание засчитывается пользователю один раз; дата, минуты, заметка |

Связи: платформа → задания — «один-ко-многим»; пользователи ↔ задания — «многие-ко-многим» через `solves`.

## 1. `sql/schema.sql`

В начале `PRAGMA foreign_keys = ON;` и `DROP TABLE IF EXISTS` для каждой таблицы, чтобы файл можно было запускать повторно. Дальше `CREATE TABLE`.

- [x] сделано

Четыре таблицы: `Platforms`, `Users`, `Challenges`, `Solves`. Файл запускается два раза подряд без ошибок.

**Мои ошибки по дороге.**

- Забыл `;` после `CREATE TABLE` и запятую между столбцами.
- `DEFAULT 'User'` поставил на логин, а значение по умолчанию нужно роли.
- `UNIQUE` не запрещает `NULL`, поэтому обязательным столбцам нужен ещё и `NOT NULL`.
- `UNIQUE` на каждом столбце по отдельности означал бы одно задание на площадку и одно решение на пользователя. Уникальной должна быть пара: `UNIQUE (PlatformId, Title)` и `UNIQUE (UserID, ChallengeId)`.

## 2. `sql/seed.sql`

Настоящие данные: уровни Bandit, Natas 0–5, модули HTB Academy, курсы NetAcad, уроки SQLBolt. Минимум 3 пользователя (я и два тестовых, один `admin`), 20 заданий и 20 решений. Пароли только выдуманные: репозиторий будет публичным.

- [x] сделано

В базе 7 площадок, 3 пользователя (один `admin`), 48 заданий и 47 решений. NetAcad оставлен как площадка, его курсы в задания не добавлял. Даты и минуты в решениях приблизительные, по памяти.

**Мои ошибки по дороге:** пропущенные `;` и запятые между строками `VALUES`, незакрытая кавычка в адресе. Двойной слэш в адресе ни при чём: это `nano` подсвечивает `//` как комментарий.

## 3. Сборка базы

Две команды, их можно повторять сколько угодно:

```bash
sqlite3 data/tracker.db < sql/schema.sql
sqlite3 data/tracker.db < sql/seed.sql
```

- [x] проверено: повторный запуск проходит без ошибок

Обе команды выполняются два раза подряд без ошибок. Повторять только `seed.sql` нельзя: будет `UNIQUE constraint failed`, поэтому сначала всегда `schema.sql`.

## 4. `sql/queries.sql` — 8 запросов к своей базе

- [x] решено в каждой категории (в задании было «на каждой платформе», заменил)
- [x] среднее время по категориям
- [x] ещё не решённые задания
- [x] самое долгое решение
- [x] число решений по дням
- [x] платформы, где решено больше пяти
- [x] доля решённого по платформам в процентах
- [x] последние 5 решений с названием задания и платформы

### Запрос 1 — решено в каждой категории

```sql
SELECT Category, COUNT(*) AS Solved
FROM Solves
JOIN Challenges ON Solves.ChallengeId = Challenges.id
GROUP BY Category;
```

Результат: `linux` — 21, `sql` — 20, `web` — 6, всего 47.

**Моя ошибка:** сначала вместо `COUNT(*)` стоял `ChallengeId`. После `GROUP BY` он показывает номер задания из какой-то одной строки группы, а не количество.

### Запрос 2 — среднее время по категориям

```sql
SELECT Category, AVG(Minutes)
FROM Solves
JOIN Challenges ON Solves.ChallengeId = Challenges.id
GROUP BY Challenges.Category;
```

Результат (минуты): `linux` — 60,0, `sql` — 61,5, `web` — 90,0.

### Запрос 3 — ещё не решённые задания

```sql
SELECT Challenges.Title, Solves.Minutes
FROM Solves
FULL JOIN Challenges ON Solves.ChallengeId = Challenges.id
WHERE Minutes IS NULL;
```

Результат: одна строка, `SQL injection`.

`Minutes` объявлен `NOT NULL`, поэтому `NULL` здесь означает только одно: для задания не нашлось решения. То же можно записать через `FROM Challenges LEFT JOIN Solves`.

### Запрос 4 — самое долгое решение

```sql
SELECT Challenges.Title, Minutes
FROM Solves
JOIN Challenges ON Solves.ChallengeId = Challenges.id
ORDER BY Minutes DESC
LIMIT 1;
```

Результат: «Основной курс» (SQL Academy), 600 минут.

### Запрос 5 — число решений по дням

```sql
SELECT COUNT(id) AS TotalInDay, SolvedAt
FROM Solves
GROUP BY SolvedAt
ORDER BY SolvedAt ASC;
```

Результат: 32 дня. С 3 по 23 ноября и с 14 по 19 декабря по одному решению в день, с 22 по 26 декабря по четыре. Всего 47.

**Моя ошибка:** сначала не вывел `SolvedAt`, и по одним числам нельзя было понять, какой это день.

### Запрос 6 — платформы, где решено больше пяти

```sql
SELECT Platforms.Name
FROM Solves
JOIN Challenges ON Solves.ChallengeId = Challenges.id
JOIN Platforms ON Challenges.PlatformId = Platforms.id
GROUP BY Platforms.Name
HAVING COUNT(Platforms.Name) > 5;
```

Результат: `Bandit` и `SQLBolt`. `Natas` не вошёл: там ровно пять решений.

### Запрос 7 — доля решённого по платформам в процентах

```sql
SELECT Platforms.Name,
       ROUND(COUNT(DISTINCT Solves.ChallengeId) * 100.0 / COUNT(DISTINCT Challenges.id), 2)
FROM Challenges
JOIN Platforms ON Challenges.PlatformId = Platforms.id
LEFT JOIN Solves ON Solves.ChallengeId = Challenges.id
GROUP BY Platforms.Name;
```

Результат: `PortSwigger` — 0, `Bandit`, `HTB Academy`, `Natas`, `SQL Academy`, `SQLBolt` — 100. `NetAcad` не выводится: на нём нет заданий.

**Что понял:** доля — это «решено × 100 / всего». `LEFT JOIN` сохраняет нерешённые задания, а `100.0` вместо `100` не даёт отбросить дробную часть.

### Запрос 8 — последние 5 решений

```sql
SELECT Platforms.Name, Challenges.Title, Solves.SolvedAt
FROM Solves
JOIN Challenges ON Solves.ChallengeId = Challenges.id
JOIN Platforms ON Challenges.PlatformId = Platforms.id
ORDER BY SolvedAt DESC
LIMIT 5;
```

Результат: четыре решения за 26 декабря (SQLBolt, уроки 16–18, и модуль `INSERT` и `DELETE` в SQL Academy) и `Lesson 13` из SQLBolt за 25 декабря.

Порядок строк с одинаковой датой не определён. Чтобы он был постоянным, добавляют вторую сортировку: `ORDER BY SolvedAt DESC, Solves.id DESC`.

## 5. `README.md` со схемой связей на Mermaid

GitHub сам рисует такие диаграммы в Markdown-файлах. Пример синтаксиса для одной связи, остальное по аналогии:

```
erDiagram
    PLATFORMS ||--o{ CHALLENGES : contains
```

В `README.md` эти строки ставятся внутрь блока кода с пометкой `mermaid`. Запись `||--o{` читается так: ровно одна платформа — ноль или много заданий.

- [x] сделано

В `README.md` добавлены три связи: площадка → задания, пользователь → решения, задание → решения.

## Проверка ограничений

- [x] Проверено: дубль логина, роль `superuser` и сложность 7 база отвергает

```sql
INSERT INTO Users (Username, Password) VALUES ('Edmur', 'test');
-- UNIQUE constraint failed: Users.Username

INSERT INTO Users (Username, Password, Role) VALUES ('tester', 'test', 'superuser');
-- CHECK constraint failed: Role IN ('user', 'admin')

INSERT INTO Challenges (PlatformId, Title, Category, Difficulty) VALUES (6, 'Bandit 21', 'linux', 7);
-- CHECK constraint failed: Difficulty IN (1,2,3,4,5)
```

**Почему так (моё объяснение).** Базу я создавал сам, поэтому знаю:

- роль может быть только `user` или `admin`: на столбце стоит `CHECK`, и `superuser` он не пропустит;
- сложность 7 невозможна: в `CHECK` перечислены только 1, 2, 3, 4, 5;
- логин не может повториться: на нём стоит `UNIQUE`.

## Бонус

Теги заданий через связующую таблицу или таблицы с ключевым словом `STRICT` (в них SQLite не пустит текст в столбец `INTEGER`).

_Пока не делал._

# Глазами атакующего (15 минут)

- `UPDATE` без `WHERE` переписывает всю таблицу. Инъекция в `UPDATE` или `INSERT` опаснее инъекции в `SELECT`: атакующий не читает данные, а меняет их, например свою роль. Отсюда правило из web-week1: роль задаёт только серверный код, никогда не форма.
- Открытые пароли в `users` — осознанная дыра. В день 7 она станет одной из находок отчёта, и я её закрою.

## xkcd 327 «Exploits of a Mom»: как имя ребёнка ломает запрос школы

Ситуация комичная, но страшная. Мать дала сыну имя, в котором есть `DROP` и название таблицы учеников. Когда имя внесли в базу, таблица с данными учеников была удалена.

**Как это работает.** Имя в комиксе: `Robert'); DROP TABLE Students;--`. Программа школы склеивает запрос из строк, например так:

```sql
INSERT INTO Students (name) VALUES ('Robert'); DROP TABLE Students;--');
```

- `'` закрывает строку раньше времени;
- `)` и `;` завершают `INSERT`;
- `DROP TABLE Students;` выполняется как отдельная команда;
- `--` превращает остаток `');` в комментарий, поэтому ошибки нет.

**Защита:** параметризованный запрос (как в демо из дня 2), тогда имя остаётся просто текстом. Резервная копия нужна, чтобы восстановить данные.

# Вопросы для самопроверки

**1. Чем `PRIMARY KEY` отличается от `UNIQUE`?**
`PRIMARY KEY` — основной идентификатор строки, по нему обычно связывают таблицы. Он похож на `UNIQUE` тем, что значения не могут повторяться. Но первичный ключ в таблице только один, а ограничений `UNIQUE` может быть сколько угодно.

*Дополнение:* `UNIQUE` пропускает несколько `NULL`, поэтому обязательному столбцу нужен ещё `NOT NULL`.

**2. Что произойдёт в SQLite, если забыть `PRAGMA foreign_keys = ON`?**
Мы это проверяли в начале дня. Связи по внешним ключам не будут проверяться, удаление не вызовет ошибку, и это может привести к проблемам.

*Дополнение:* останутся «сироты». Без проверки можно и вставить строку со ссылкой на то, чего нет.

**3. Как в моей базе устроена связь «многие-ко-многим»?**
Через таблицу `Solves`: в ней есть внешние ключи, с помощью которых можно соединить все четыре таблицы.

*Уточнение:* «многие-ко-многим» здесь между пользователями и заданиями. `Solves` ссылается на `Users` и `Challenges`, а `UNIQUE (UserID, ChallengeId)` не даёт засчитать задание дважды. `Platforms` подключается уже через `Challenges` связью «один-ко-многим».

**4. Что делают `BEGIN`, `COMMIT` и `ROLLBACK`? Что означает «A» в ACID?**
`BEGIN` начинает транзакцию, в которой можно безопасно пробовать изменения. `COMMIT` сохраняет их в базу, если результат устраивает. `ROLLBACK` возвращает всё как было.

*Уточнение:* транзакция работает с самой базой, а не с её копией. Безопасно потому, что до `COMMIT` изменения можно отменить.

*«A» — Atomicity, атомарность* (этого я ещё не знал): транзакция выполняется целиком или не выполняется совсем. Половина изменений остаться не может.

**5. Почему `UPDATE` без `WHERE` опасен и как себя от него страховать?**
Он изменит все строки таблицы, поэтому нужно указывать условие. Страховка: работать внутри `BEGIN` и делать резервные копии, чтобы не испортить базу.

*Дополнение:* перед `UPDATE` полезно выполнить `SELECT` с тем же `WHERE` и посмотреть, какие строки он затронет.
