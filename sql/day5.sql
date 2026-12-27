-- День 5: роль только для чтения и строгие типы (PostgreSQL)
-- Сначала схема и данные, из папки проекта:
--   psql -d tracker -f sql/schema_pg.sql
--   psql -d tracker -f sql/seed_pg.sql
-- Роль создаётся от суперпользователя, поэтому запуск такой:
--   sudo -u postgres psql tracker < sql/day5.sql
-- Ошибки "permission denied" и "invalid input syntax" ожидаемы.


-- 1. Роль без права входа; выдаётся обычной роли (здесь anonim, подставьте свою)
CREATE ROLE tracker_ro NOLOGIN;
GRANT tracker_ro TO anonim;


-- 2. Только чтение
GRANT CONNECT ON DATABASE tracker TO tracker_ro;
GRANT USAGE ON SCHEMA public TO tracker_ro;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO tracker_ro;


-- 3. Проверка ограничений
SET ROLE tracker_ro;
SELECT current_user;
SELECT id, title FROM challenges ORDER BY id LIMIT 3;          -- работает
INSERT INTO platforms (name, address) VALUES ('test', 'test'); -- permission denied
DELETE FROM solves WHERE id = 1;                               -- permission denied
RESET ROLE;


-- 4. Права и роли в каталоге
\dp
\du
\drg


-- 5. Строгие типы: текст в столбец INTEGER
INSERT INTO solves (userid, challengeid, solvedat, minutes)
VALUES (
  (SELECT id FROM users WHERE username = 'God'),
  (SELECT id FROM challenges WHERE title = 'Lesson 2'),
  '2026-12-27',
  'долго'                                                      -- invalid input syntax
);
