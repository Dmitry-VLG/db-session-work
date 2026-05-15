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
ranked_cars AS (
    SELECT
        car_name,
        car_class,
        average_position,
        race_count,
        RANK() OVER (
            PARTITION BY car_class
            ORDER BY average_position
        ) AS rank_in_class
    FROM car_stats
)
SELECT
    car_name,
    car_class,
    average_position,
    race_count
FROM ranked_cars
WHERE rank_in_class = 1
ORDER BY average_position, car_name;