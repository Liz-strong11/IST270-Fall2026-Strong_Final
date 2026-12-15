-- IST 270 Final Project — Part 1
-- Student: Elizabeth Strong
-- Create the 13 tables from the instructor-supplied design.
-- Include constraints, two reporting views, and one additional reusable object.
-- Write reset statements only for your dedicated project database.
-- Your SQL goes below.




-- Reset objects for repeatable rebuilds
DROP VIEW IF EXISTS vw_daily_box_office, vw_showtime_occupancy;
DROP FUNCTION IF EXISTS showtime_ticket_revenue(integer);
DROP TABLE IF EXISTS sale_items, sales, tickets, concession_items,
  employees, customers, showtimes, seats, movie_genres, movies,
  genres, auditoriums, locations;

-- 1. Facilities
CREATE TABLE locations (
  location_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  location_name VARCHAR(80) NOT NULL UNIQUE,
  city VARCHAR(80) NOT NULL
);

CREATE TABLE auditoriums (
  auditorium_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  location_id INTEGER NOT NULL
    REFERENCES locations(location_id) ON DELETE CASCADE,
  auditorium_name VARCHAR(10) NOT NULL,
  capacity INTEGER NOT NULL CHECK (capacity > 0),
  UNIQUE (location_id, auditorium_name)
);

CREATE TABLE seats (
  seat_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  auditorium_id INTEGER NOT NULL
    REFERENCES auditoriums(auditorium_id) ON DELETE CASCADE,
  row_label VARCHAR(3) NOT NULL,
  seat_number INTEGER NOT NULL CHECK (seat_number > 0),
  UNIQUE (auditorium_id, row_label, seat_number)
);

-- 2. Catalog
CREATE TABLE genres (
  genre_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  genre_name VARCHAR(40) NOT NULL UNIQUE
);

CREATE TABLE movies (
  movie_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  title VARCHAR(160) NOT NULL,
  rating VARCHAR(10) NOT NULL
    CHECK (rating IN ('G','PG','PG-13','R','NC-17','NR')),
  runtime_minutes INTEGER NOT NULL CHECK (runtime_minutes > 0),
  release_date DATE NOT NULL
);

CREATE TABLE movie_genres (
  movie_id INTEGER NOT NULL
    REFERENCES movies(movie_id) ON DELETE CASCADE,
  genre_id INTEGER NOT NULL
    REFERENCES genres(genre_id) ON DELETE CASCADE,
  PRIMARY KEY (movie_id, genre_id)
);

-- 3. Showtimes & People
CREATE TABLE showtimes (
  showtime_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  movie_id INTEGER NOT NULL REFERENCES movies(movie_id),
  auditorium_id INTEGER NOT NULL REFERENCES auditoriums(auditorium_id),
  show_date DATE NOT NULL,
  start_time TIME NOT NULL,
  ticket_price NUMERIC(8,2) NOT NULL CHECK (ticket_price >= 0)
);

CREATE TABLE customers (
  customer_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  first_name VARCHAR(60) NOT NULL,
  last_name VARCHAR(60) NOT NULL,
  email VARCHAR(160) UNIQUE,
  join_date DATE NOT NULL DEFAULT CURRENT_DATE,
  loyalty_tier VARCHAR(20) NOT NULL DEFAULT 'Standard'
    CHECK (loyalty_tier IN ('Standard','Silver','Gold','Platinum'))
);

CREATE TABLE employees (
  employee_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  location_id INTEGER NOT NULL REFERENCES locations(location_id),
  first_name VARCHAR(60) NOT NULL,
  last_name VARCHAR(60) NOT NULL,
  role VARCHAR(40) NOT NULL
    CHECK (role IN ('Manager','Box Office','Concessions','Projectionist','Usher'))
);

-- 4. Tickets & Concession Items
CREATE TABLE tickets (
  ticket_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  showtime_id INTEGER NOT NULL REFERENCES showtimes(showtime_id),
  seat_id INTEGER NOT NULL REFERENCES seats(seat_id),
  customer_id INTEGER REFERENCES customers(customer_id) ON DELETE SET NULL,
  price_paid NUMERIC(8,2) NOT NULL CHECK (price_paid >= 0),
  purchased_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (showtime_id, seat_id)
);

CREATE TABLE concession_items (
  item_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  item_name VARCHAR(80) NOT NULL UNIQUE,
  category VARCHAR(40) NOT NULL,
  price NUMERIC(8,2) NOT NULL CHECK (price >= 0),
  stock_quantity INTEGER NOT NULL DEFAULT 0 CHECK (stock_quantity >= 0)
);

-- 5. Sales & Line Items
CREATE TABLE sales (
  sale_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  customer_id INTEGER REFERENCES customers(customer_id) ON DELETE SET NULL,
  employee_id INTEGER REFERENCES employees(employee_id),
  sold_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE sale_items (
  sale_id INTEGER NOT NULL REFERENCES sales(sale_id) ON DELETE CASCADE,
  item_id INTEGER NOT NULL REFERENCES concession_items(item_id),
  quantity INTEGER NOT NULL CHECK (quantity > 0),
  unit_price NUMERIC(8,2) NOT NULL CHECK (unit_price >= 0),
  PRIMARY KEY (sale_id, item_id)
);

-- 6. Reporting Views
CREATE VIEW vw_daily_box_office AS
SELECT s.show_date, l.location_id, l.location_name,
       m.movie_id, m.title, COUNT(t.ticket_id) AS tickets_sold,
       COALESCE(SUM(t.price_paid), 0) AS revenue
FROM showtimes s
JOIN movies m ON m.movie_id = s.movie_id
JOIN auditoriums a ON a.auditorium_id = s.auditorium_id
JOIN locations l ON l.location_id = a.location_id
LEFT JOIN tickets t ON t.showtime_id = s.showtime_id
GROUP BY s.show_date, l.location_id, l.location_name,
         m.movie_id, m.title;

CREATE VIEW vw_showtime_occupancy AS
SELECT s.showtime_id, s.show_date, s.start_time, m.title,
       a.auditorium_id, a.capacity,
       COUNT(t.ticket_id) AS tickets_sold,
       ROUND(100.0 * COUNT(t.ticket_id) / a.capacity, 2)
         AS occupancy_pct
FROM showtimes s
JOIN movies m ON m.movie_id = s.movie_id
JOIN auditoriums a ON a.auditorium_id = s.auditorium_id
LEFT JOIN tickets t ON t.showtime_id = s.showtime_id
GROUP BY s.showtime_id, s.show_date, s.start_time, m.title,
         a.auditorium_id, a.capacity;

-- 7. Function
CREATE FUNCTION showtime_ticket_revenue(p_showtime_id INTEGER)
RETURNS NUMERIC
LANGUAGE SQL
AS $$
SELECT COALESCE(SUM(price_paid), 0)
FROM tickets
WHERE showtime_id = p_showtime_id;
$$;
