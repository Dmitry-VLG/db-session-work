WITH hotel_categories AS (
    SELECT
        h.ID_hotel,
        h.name AS hotel_name,
        CASE
            WHEN AVG(r.price) < 175 THEN 'Дешевый'
            WHEN AVG(r.price) BETWEEN 175 AND 300 THEN 'Средний'
            ELSE 'Дорогой'
        END AS hotel_type,
        CASE
            WHEN AVG(r.price) < 175 THEN 1
            WHEN AVG(r.price) BETWEEN 175 AND 300 THEN 2
            ELSE 3
        END AS hotel_type_rank
    FROM Hotel h
    JOIN Room r ON r.ID_hotel = h.ID_hotel
    GROUP BY h.ID_hotel, h.name
),
customer_hotel_visits AS (
    SELECT DISTINCT
        c.ID_customer,
        c.name,
        hc.hotel_name,
        hc.hotel_type,
        hc.hotel_type_rank
    FROM Customer c
    JOIN Booking b ON b.ID_customer = c.ID_customer
    JOIN Room r ON r.ID_room = b.ID_room
    JOIN hotel_categories hc ON hc.ID_hotel = r.ID_hotel
),
customer_preferences AS (
    SELECT
        ID_customer,
        MAX(hotel_type_rank) AS preferred_rank
    FROM customer_hotel_visits
    GROUP BY ID_customer
)
SELECT
    chv.ID_customer,
    chv.name,
    CASE cp.preferred_rank
        WHEN 1 THEN 'Дешевый'
        WHEN 2 THEN 'Средний'
        WHEN 3 THEN 'Дорогой'
    END AS preferred_hotel_type,
    STRING_AGG(DISTINCT chv.hotel_name, ',' ORDER BY chv.hotel_name) AS visited_hotels
FROM customer_hotel_visits chv
JOIN customer_preferences cp ON cp.ID_customer = chv.ID_customer
GROUP BY chv.ID_customer, chv.name, cp.preferred_rank
ORDER BY cp.preferred_rank, chv.ID_customer;