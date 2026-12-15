-- IST 270 Final Project — Part 1
-- Student: Elizabeth Strong
-- Show table counts, both views, your reusable object, and a rejected constraint test.
-- Verify capacity/seat counts, ticket-seat auditorium agreement,
-- non-overlapping showtimes, and at least one item per concession sale.
-- Your SQL goes below.




-- 1. View checks
SELECT * FROM vw_daily_box_office
ORDER BY show_date, location_id, movie_id LIMIT 10;

SELECT * FROM vw_showtime_occupancy
ORDER BY showtime_id LIMIT 10;

-- 2. Function checks (expect 128.00 and 0)
SELECT showtime_ticket_revenue(1);
SELECT showtime_ticket_revenue(5);

-- 3. Row counts across all 13 tables
SELECT COUNT(*) AS location_count FROM locations;
SELECT COUNT(*) AS auditorium_count FROM auditoriums;
SELECT COUNT(*) AS genre_count FROM genres;
SELECT COUNT(*) AS movie_count FROM movies;
SELECT COUNT(*) AS movie_genre_count FROM movie_genres;
SELECT COUNT(*) AS seat_count FROM seats;
SELECT COUNT(*) AS showtime_count FROM showtimes;
SELECT COUNT(*) AS customer_count FROM customers;
SELECT COUNT(*) AS employee_count FROM employees;
SELECT COUNT(*) AS ticket_count FROM tickets;
SELECT COUNT(*) AS concession_item_count FROM concession_items;
SELECT COUNT(*) AS sale_count FROM sales;
SELECT COUNT(*) AS sale_item_count FROM sale_items;

-- 4A. Capacity matches number of fixed seats (expect 0 rows)
SELECT a.auditorium_id, a.capacity, COUNT(se.seat_id) AS seats
FROM auditoriums a
LEFT JOIN seats se ON se.auditorium_id = a.auditorium_id
GROUP BY a.auditorium_id, a.capacity
HAVING a.capacity <> COUNT(se.seat_id);

-- 4B. Ticket seats belong to showtime auditorium (expect 0 rows)
SELECT t.ticket_id
FROM tickets t
JOIN showtimes s ON s.showtime_id = t.showtime_id
JOIN seats se ON se.seat_id = t.seat_id
WHERE se.auditorium_id <> s.auditorium_id;

-- 4C. Every concession sale has at least one item line (expect 0 rows)
SELECT sa.sale_id
FROM sales sa
LEFT JOIN sale_items si ON si.sale_id = sa.sale_id
WHERE si.sale_id IS NULL;

-- 4D. No overlapping showtimes in the same auditorium (expect 0 rows)
WITH schedule AS (
  SELECT s.showtime_id, s.auditorium_id,
         s.show_date + s.start_time AS starts,
         s.show_date + s.start_time
           + m.runtime_minutes * INTERVAL '1 minute' AS ends
  FROM showtimes s
  JOIN movies m ON m.movie_id = s.movie_id
)
SELECT a.showtime_id, b.showtime_id AS conflicts_with
FROM schedule a
JOIN schedule b ON b.auditorium_id = a.auditorium_id
WHERE a.showtime_id < b.showtime_id
  AND a.starts < b.ends
  AND b.starts < a.ends;