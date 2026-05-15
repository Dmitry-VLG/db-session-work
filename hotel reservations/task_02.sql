WITH booking_stats AS (
    SELECT
        c.ID_customer,
        c.name,
        COUNT(b.ID_booking) AS total_bookings,
        COUNT(DISTINCT h.ID_hotel) AS unique_hotels,
        SUM(r.price) AS total_spent
    FROM Customer c
    JOIN Booking b ON b.ID_customer = c.ID_customer
    JOIN Room r ON r.ID_room = b.ID_room
    JOIN Hotel h ON h.ID_hotel = r.ID_hotel
    GROUP BY c.ID_customer, c.name
),
multi_hotel_clients AS (
    SELECT
        ID_customer,
        name,
        total_bookings,
        unique_hotels,
        total_spent
    FROM booking_stats
    WHERE total_bookings > 2
      AND unique_hotels > 1
),
high_spending_clients AS (
    SELECT
        ID_customer,
        name,
        total_spent,
        total_bookings
    FROM booking_stats
    WHERE total_spent > 500
)
SELECT
    mh.ID_customer,
    mh.name,
    mh.total_bookings,
    mh.total_spent,
    mh.unique_hotels
FROM multi_hotel_clients mh
JOIN high_spending_clients hs ON hs.ID_customer = mh.ID_customer
ORDER BY mh.total_spent;