-- 1. Решено в каждой категории
SELECT Category, COUNT(*) AS Solved
FROM Solves
JOIN Challenges ON Solves.ChallengeId = Challenges.id
GROUP BY Category;

-- 2. Среднее время по категориям
SELECT Category, AVG(Minutes)
FROM Solves
JOIN Challenges ON Solves.ChallengeId = Challenges.id
GROUP BY Challenges.Category;

-- 3. Ещё не решённые задания
SELECT Challenges.Title, Solves.Minutes
FROM Solves
FULL JOIN Challenges ON Solves.ChallengeId = Challenges.id
WHERE Minutes IS NULL;

-- 4. Самое долгое решение
SELECT Challenges.Title, Minutes
FROM Solves
JOIN Challenges ON Solves.ChallengeId = Challenges.id
ORDER BY Minutes DESC
LIMIT 1;

-- 5. Число решений по дням
SELECT COUNT(id) AS TotalInDay, SolvedAt
FROM Solves
GROUP BY SolvedAt
ORDER BY SolvedAt ASC;

-- 6. Платформы, где решено больше пяти
SELECT Platforms.Name
FROM Solves
JOIN Challenges ON Solves.ChallengeId = Challenges.id
JOIN Platforms ON Challenges.PlatformId = Platforms.id
GROUP BY Platforms.Name
HAVING COUNT(Platforms.Name) > 5;

-- 7. Доля решённого по платформам в процентах
SELECT Platforms.Name,
       ROUND(COUNT(DISTINCT Solves.ChallengeId) * 100.0 / COUNT(DISTINCT Challenges.id), 2)
FROM Challenges
JOIN Platforms ON Challenges.PlatformId = Platforms.id
LEFT JOIN Solves ON Solves.ChallengeId = Challenges.id
GROUP BY Platforms.Name;

-- 8. Последние 5 решений
SELECT Platforms.Name, Challenges.Title, Solves.SolvedAt
FROM Solves
JOIN Challenges ON Solves.ChallengeId = Challenges.id
JOIN Platforms ON Challenges.PlatformId = Platforms.id
ORDER BY SolvedAt DESC
LIMIT 5;
