SELECT
    v.maker,
    v.model
FROM Vehicle v
JOIN Motorcycle m ON m.model = v.model
WHERE m.horsepower > 150
  AND m.price < 20000
  AND m.type = 'Sport'
ORDER BY m.horsepower DESC;