WITH car_stats AS (
    SELECT
        c.name AS car_name,
        c.class AS car_class,
        ROUND(AVG(r.position)::NUMERIC, 4) AS average_position,
        COUNT(*) AS race_count
    FROM Cars c
    JOIN Results r ON r.car = c.name
    GROUP BY c.name, c.class
),
class_stats AS (
    SELECT
        c.class AS car_class,
        ROUND(AVG(r.position)::NUMERIC, 4) AS class_average_position,
        COUNT(*) AS total_races
    FROM Cars c
    JOIN Results r ON r.car = c.name
    GROUP BY c.class
),
best_classes AS (
    SELECT car_class
    FROM class_stats
    WHERE class_average_position = (
        SELECT MIN(class_average_position)
        FROM class_stats
    )
)
SELECT
    cs.car_name,
    cs.car_class,
    cs.average_position,
    cs.race_count,
    cl.country AS car_country,
    cls.total_races
FROM car_stats cs
JOIN best_classes bc ON bc.car_class = cs.car_class
JOIN class_stats cls ON cls.car_class = cs.car_class
JOIN Classes cl ON cl.class = cs.car_class
ORDER BY cs.average_position, cs.car_name;