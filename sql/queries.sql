-- IST 270 Final Project — Part 2
-- Student: Elizabeth Strong
-- See docs/QUESTIONS.md. For each answer include the question,
-- your SQL, and a brief explanation of its business value.
-- Question 15 must end with ROLLBACK.


-- 1. List all showtimes for Dune: Part Two on December 5, 2026, ordered by start time.
SELECT
    s.showtime_id,
    m.title,
    s.show_date,
    s.start_time,
    s.ticket_price,
    a.auditorium_id,
    a.auditorium_name,
    l.location_name
FROM showtimes s
JOIN movies m ON m.movie_id = s.movie_id
JOIN auditoriums a ON a.auditorium_id = s.auditorium_id
JOIN locations l ON l.location_id = a.location_id
WHERE m.title = 'Dune: Part Two'
  AND s.show_date = DATE '2026-12-05'
ORDER BY s.start_time, s.showtime_id;


-- 2. Show daily ticket revenue for December 2026, ordered by show date.
-- Revenue is attributed to the show date, not the purchase timestamp.
SELECT
    s.show_date,
    COALESCE(SUM(t.price_paid), 0) AS daily_ticket_revenue
FROM showtimes s
LEFT JOIN tickets t ON t.showtime_id = s.showtime_id
WHERE s.show_date >= DATE '2026-12-01'
  AND s.show_date < DATE '2027-01-01'
GROUP BY s.show_date
ORDER BY s.show_date;


-- 3. Show the three most attended showtimes by tickets sold.
-- Include movie titles and use showtime_id to break ties.
SELECT
    s.showtime_id,
    m.title,
    s.show_date,
    s.start_time,
    COUNT(t.ticket_id) AS tickets_sold
FROM showtimes s
JOIN movies m ON m.movie_id = s.movie_id
LEFT JOIN tickets t ON t.showtime_id = s.showtime_id
GROUP BY s.showtime_id, m.title, s.show_date, s.start_time
ORDER BY tickets_sold DESC, s.showtime_id ASC
LIMIT 3;


-- 4. List movies with total ticket revenue above $20.
SELECT
    m.movie_id,
    m.title,
    COALESCE(SUM(t.price_paid), 0) AS total_ticket_revenue
FROM movies m
LEFT JOIN showtimes s ON s.movie_id = m.movie_id
LEFT JOIN tickets t ON t.showtime_id = s.showtime_id
GROUP BY m.movie_id, m.title
HAVING COALESCE(SUM(t.price_paid), 0) > 20
ORDER BY total_ticket_revenue DESC, m.movie_id;


-- 5. List customers whose total ticket spending is above the average total ticket spending
-- of customers who have purchased at least one ticket. Exclude guest tickets from that average.
WITH customer_ticket_totals AS (
    SELECT
        c.customer_id,
        c.first_name,
        c.last_name,
        COALESCE(SUM(t.price_paid), 0) AS total_ticket_spend
    FROM customers c
    LEFT JOIN tickets t ON t.customer_id = c.customer_id
    GROUP BY c.customer_id, c.first_name, c.last_name
),
active_buyer_avg AS (
    SELECT AVG(customer_spend) AS avg_spend
    FROM (
        SELECT
            customer_id,
            SUM(price_paid) AS customer_spend
        FROM tickets
        WHERE customer_id IS NOT NULL
        GROUP BY customer_id
    ) sub
)
SELECT
    ctt.customer_id,
    ctt.first_name,
    ctt.last_name,
    ctt.total_ticket_spend
FROM customer_ticket_totals ctt
CROSS JOIN active_buyer_avg aba
WHERE ctt.total_ticket_spend > aba.avg_spend
ORDER BY ctt.total_ticket_spend DESC, ctt.customer_id;


-- 6. Using a Common Table Expression, compute total ticket and concession spending
-- per registered customer and show the top five. Use customer_id to break ties.
WITH ticket_spend AS (
    SELECT
        customer_id,
        SUM(price_paid) AS ticket_total
    FROM tickets
    WHERE customer_id IS NOT NULL
    GROUP BY customer_id
),
concession_spend AS (
    SELECT
        sa.customer_id,
        SUM(si.quantity * si.unit_price) AS concession_total
    FROM sales sa
    JOIN sale_items si ON si.sale_id = sa.sale_id
    WHERE sa.customer_id IS NOT NULL
    GROUP BY sa.customer_id
),
customer_combined_spend AS (
    SELECT
        c.customer_id,
        c.first_name,
        c.last_name,
        COALESCE(ts.ticket_total, 0) AS ticket_spend,
        COALESCE(cs.concession_total, 0) AS concession_spend,
        COALESCE(ts.ticket_total, 0) + COALESCE(cs.concession_total, 0) AS total_spend
    FROM customers c
    LEFT JOIN ticket_spend ts ON ts.customer_id = c.customer_id
    LEFT JOIN concession_spend cs ON cs.customer_id = c.customer_id
)
SELECT
    customer_id,
    first_name,
    last_name,
    ticket_spend,
    concession_spend,
    total_spend
FROM customer_combined_spend
ORDER BY total_spend DESC, customer_id ASC
LIMIT 5;


-- 7. Rank movies by ticket revenue within each genre using RANK().
-- A movie with multiple genres participates in each genre ranking.
SELECT
    g.genre_id,
    g.genre_name,
    m.movie_id,
    m.title,
    COALESCE(SUM(t.price_paid), 0) AS ticket_revenue,
    RANK() OVER (
        PARTITION BY g.genre_id
        ORDER BY COALESCE(SUM(t.price_paid), 0) DESC, m.movie_id ASC
    ) AS genre_rank
FROM genres g
JOIN movie_genres mg ON mg.genre_id = g.genre_id
JOIN movies m ON m.movie_id = mg.movie_id
LEFT JOIN showtimes s ON s.movie_id = m.movie_id
LEFT JOIN tickets t ON t.showtime_id = s.showtime_id
GROUP BY g.genre_id, g.genre_name, m.movie_id, m.title
ORDER BY g.genre_name, genre_rank, m.title;


-- 8. Show daily ticket revenue and its running total for December 2026, ordered by show date.
-- Include dates with ticket revenue; do not include other months.
WITH daily_rev AS (
    SELECT
        s.show_date,
        SUM(t.price_paid) AS daily_revenue
    FROM showtimes s
    JOIN tickets t ON t.showtime_id = s.showtime_id
    WHERE s.show_date >= DATE '2026-12-01'
      AND s.show_date < DATE '2027-01-01'
    GROUP BY s.show_date
)
SELECT
    show_date,
    daily_revenue,
    SUM(daily_revenue) OVER (ORDER BY show_date) AS running_total_revenue
FROM daily_rev
ORDER BY show_date;


-- 9. List registered customers who bought tickets but have never made a concession purchase.
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    c.email
FROM customers c
WHERE EXISTS (
    SELECT 1
    FROM tickets t
    WHERE t.customer_id = c.customer_id
)
AND NOT EXISTS (
    SELECT 1
    FROM sales sa
    WHERE sa.customer_id = c.customer_id
)
ORDER BY c.customer_id;


-- 10. List every showtime and any matching ticket customer_id, including showtimes with no tickets.
-- A guest ticket has a NULL customer_id; include ticket_id so it can be distinguished from an unsold showtime.
SELECT
    s.showtime_id,
    s.show_date,
    s.start_time,
    m.title,
    t.ticket_id,
    t.customer_id
FROM showtimes s
JOIN movies m ON m.movie_id = s.movie_id
LEFT JOIN tickets t ON t.showtime_id = s.showtime_id
ORDER BY s.showtime_id, t.ticket_id;


-- 11. Reconcile registered customers and concession sales, including customers with no sales
-- and guest sales with no registered customer. Show customer_id and sale_id.
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    sa.sale_id,
    sa.sold_at
FROM customers c
FULL OUTER JOIN sales sa ON sa.customer_id = c.customer_id
ORDER BY c.customer_id NULLS LAST, sa.sale_id NULLS LAST;


-- 12. Classify each showtime by occupancy:
-- Empty = 0 tickets; Low = more than 0 but below 40%; Moderate = 40% to below 75%;
-- High = 75% to below 100%; Sold Out = 100%. Show tickets sold and capacity.
SELECT
    s.showtime_id,
    s.show_date,
    s.start_time,
    m.title,
    COUNT(t.ticket_id) AS tickets_sold,
    a.capacity,
    CASE
        WHEN COUNT(t.ticket_id) = 0 THEN 'Empty'
        WHEN (100.0 * COUNT(t.ticket_id) / a.capacity) < 40 THEN 'Low'
        WHEN (100.0 * COUNT(t.ticket_id) / a.capacity) < 75 THEN 'Moderate'
        WHEN (100.0 * COUNT(t.ticket_id) / a.capacity) < 100 THEN 'High'
        ELSE 'Sold Out'
    END AS occupancy_tier
FROM showtimes s
JOIN movies m ON m.movie_id = s.movie_id
JOIN auditoriums a ON a.auditorium_id = s.auditorium_id
LEFT JOIN tickets t ON t.showtime_id = s.showtime_id
GROUP BY s.showtime_id, s.show_date, s.start_time, m.title, a.capacity
ORDER BY s.showtime_id;


-- 13. Find customers whose email uses gmail.com or whose last name starts with J.
-- Match without regard to letter case and handle missing emails.
SELECT
    customer_id,
    first_name,
    last_name,
    email
FROM customers
WHERE COALESCE(LOWER(email), '') LIKE '%@gmail.com'
   OR last_name ILIKE 'J%'
ORDER BY customer_id;


-- 14. Count weekday versus weekend showtimes in December 2026 using EXTRACT(DOW FROM show_date).
-- Saturday and Sunday are weekend days.
SELECT
    CASE
        WHEN EXTRACT(DOW FROM show_date) IN (0, 6) THEN 'Weekend'
        ELSE 'Weekday'
    END AS day_type,
    COUNT(*) AS showtime_count
FROM showtimes
WHERE show_date >= DATE '2026-12-01'
  AND show_date < DATE '2027-01-01'
GROUP BY
    CASE
        WHEN EXTRACT(DOW FROM show_date) IN (0, 6) THEN 'Weekend'
        ELSE 'Weekday'
    END
ORDER BY day_type;


-- 15. Increase ticket_price by 10% for weekend showtimes in December 2026, rounding to two decimal places.
-- Preview the affected rows, perform the UPDATE with a WHERE clause inside a transaction,
-- verify the changed rows, and ROLLBACK to preserve the original data.
-- Historical tickets.price_paid must remain unchanged.

-- Step 15a: Preview affected showtimes
SELECT
    showtime_id,
    show_date,
    start_time,
    ticket_price AS current_ticket_price,
    ROUND(ticket_price * 1.10, 2) AS new_ticket_price
FROM showtimes
WHERE show_date >= DATE '2026-12-01'
  AND show_date < DATE '2027-01-01'
  AND EXTRACT(DOW FROM show_date) IN (0, 6)
ORDER BY showtime_id;

-- Step 15b: Update inside a transaction, verify changed rows, then ROLLBACK
BEGIN;

UPDATE showtimes
SET ticket_price = ROUND(ticket_price * 1.10, 2)
WHERE show_date >= DATE '2026-12-01'
  AND show_date < DATE '2027-01-01'
  AND EXTRACT(DOW FROM show_date) IN (0, 6);

SELECT
    showtime_id,
    show_date,
    start_time,
    ticket_price AS updated_ticket_price
FROM showtimes
WHERE show_date >= DATE '2026-12-01'
  AND show_date < DATE '2027-01-01'
  AND EXTRACT(DOW FROM show_date) IN (0, 6)
ORDER BY showtime_id
LIMIT 15;

ROLLBACK;