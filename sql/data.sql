-- IST 270 Final Project — Part 1
-- Student: Elizabeth Strong
-- Use the supplied CSV files to populate your tables with SQL.
-- Keep the supplied IDs, historical prices, and blank-as-NULL convention.
-- Read docs/POPULATING_WITH_SQL.md before writing your script.
-- Your SQL goes below.



BEGIN;

-- Load group 1
COPY locations (location_id, location_name, city)
FROM '/project-data/locations.csv'
WITH (FORMAT csv, HEADER true, NULL '');

COPY genres (genre_id, genre_name)
FROM '/project-data/genres.csv'
WITH (FORMAT csv, HEADER true, NULL '');

COPY movies (movie_id, title, rating, runtime_minutes, release_date)
FROM '/project-data/movies.csv'
WITH (FORMAT csv, HEADER true, NULL '');

COPY customers (customer_id, first_name, last_name, email, join_date, loyalty_tier)
FROM '/project-data/customers.csv'
WITH (FORMAT csv, HEADER true, NULL '');

COPY concession_items (item_id, item_name, category, price, stock_quantity)
FROM '/project-data/concession_items.csv'
WITH (FORMAT csv, HEADER true, NULL '');

-- Load group 2
COPY auditoriums (auditorium_id, location_id, auditorium_name, capacity)
FROM '/project-data/auditoriums.csv'
WITH (FORMAT csv, HEADER true, NULL '');

COPY employees (employee_id, location_id, first_name, last_name, role)
FROM '/project-data/employees.csv'
WITH (FORMAT csv, HEADER true, NULL '');

COPY movie_genres (movie_id, genre_id)
FROM '/project-data/movie_genres.csv'
WITH (FORMAT csv, HEADER true, NULL '');

-- Load group 3: seats via staging table
CREATE TEMP TABLE source_seats (
  seat_id INTEGER,
  auditorium_id INTEGER,
  row_label VARCHAR(3),
  seat_number INTEGER
);

COPY source_seats (seat_id, auditorium_id, row_label, seat_number)
FROM '/project-data/seats.csv'
WITH (FORMAT csv, HEADER true, NULL '');

INSERT INTO seats (seat_id, auditorium_id, row_label, seat_number)
OVERRIDING SYSTEM VALUE
SELECT seat_id, auditorium_id, row_label, seat_number
FROM source_seats;

DROP TABLE source_seats;

-- Load group 3: showtimes via staging table
CREATE TEMP TABLE source_showtimes (
  showtime_id INTEGER,
  movie_id INTEGER,
  auditorium_id INTEGER,
  show_date DATE,
  start_time TIME,
  ticket_price NUMERIC(8,2)
);

COPY source_showtimes (showtime_id, movie_id, auditorium_id, show_date, start_time, ticket_price)
FROM '/project-data/showtimes.csv'
WITH (FORMAT csv, HEADER true, NULL '');

INSERT INTO showtimes (showtime_id, movie_id, auditorium_id, show_date, start_time, ticket_price)
OVERRIDING SYSTEM VALUE
SELECT showtime_id, movie_id, auditorium_id, show_date, start_time, ticket_price
FROM source_showtimes;

DROP TABLE source_showtimes;

-- Load group 4
COPY tickets (ticket_id, showtime_id, seat_id, customer_id, price_paid, purchased_at)
FROM '/project-data/tickets.csv'
WITH (FORMAT csv, HEADER true, NULL '');

COPY sales (sale_id, customer_id, employee_id, sold_at)
FROM '/project-data/sales.csv'
WITH (FORMAT csv, HEADER true, NULL '');

-- Load group 5
COPY sale_items (sale_id, item_id, quantity, unit_price)
FROM '/project-data/sale_items.csv'
WITH (FORMAT csv, HEADER true, NULL '');

-- Restart identity sequences at next unused ID
ALTER TABLE locations ALTER COLUMN location_id RESTART WITH 4;
ALTER TABLE genres ALTER COLUMN genre_id RESTART WITH 11;
ALTER TABLE movies ALTER COLUMN movie_id RESTART WITH 16;
ALTER TABLE customers ALTER COLUMN customer_id RESTART WITH 6001;
ALTER TABLE concession_items ALTER COLUMN item_id RESTART WITH 11;
ALTER TABLE auditoriums ALTER COLUMN auditorium_id RESTART WITH 13;
ALTER TABLE employees ALTER COLUMN employee_id RESTART WITH 16;
ALTER TABLE seats ALTER COLUMN seat_id RESTART WITH 961;
ALTER TABLE showtimes ALTER COLUMN showtime_id RESTART WITH 1513;
ALTER TABLE tickets ALTER COLUMN ticket_id RESTART WITH 60457;
ALTER TABLE sales ALTER COLUMN sale_id RESTART WITH 6001;

COMMIT;