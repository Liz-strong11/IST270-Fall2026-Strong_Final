# Source data dictionary

Columns below appear in CSV header order. PK = primary key; FK = foreign key.
The Brightspace design packet is authoritative for constraints and defaults.
CSV IDs are fixed source identifiers, even when the destination uses identity columns.

## locations

Theater locations and their cities. 3 source rows.

Primary key: `location_id`.

| Column | PostgreSQL type | Nullable | Reference / meaning |
| --- | --- | --- | --- |
| `location_id` | `INTEGER` | No | Supplied ID; preserve this value. |
| `location_name` | `VARCHAR(80)` | No |  |
| `city` | `VARCHAR(80)` | No |  |

## auditoriums

Four screens per location; capacity is the number of fixed seats. 12 source rows.

Primary key: `auditorium_id`.

| Column | PostgreSQL type | Nullable | Reference / meaning |
| --- | --- | --- | --- |
| `auditorium_id` | `INTEGER` | No | Supplied ID; preserve this value. |
| `location_id` | `INTEGER` | No | FK → `locations.location_id` |
| `auditorium_name` | `VARCHAR(10)` | No |  |
| `capacity` | `INTEGER` | No | 80 fixed seats per auditorium; matches seats.csv. |

## genres

Movie genre catalog. 10 source rows.

Primary key: `genre_id`.

| Column | PostgreSQL type | Nullable | Reference / meaning |
| --- | --- | --- | --- |
| `genre_id` | `INTEGER` | No | Supplied ID; preserve this value. |
| `genre_name` | `VARCHAR(40)` | No |  |

## movies

Repertory movie catalog and scheduling details. 15 source rows.

Primary key: `movie_id`.

| Column | PostgreSQL type | Nullable | Reference / meaning |
| --- | --- | --- | --- |
| `movie_id` | `INTEGER` | No | Supplied ID; preserve this value. |
| `title` | `VARCHAR(160)` | No |  |
| `rating` | `VARCHAR(10)` | No |  |
| `runtime_minutes` | `INTEGER` | No | Positive duration in minutes. |
| `release_date` | `DATE` | No |  |

## movie_genres

Movie-to-genre assignments; each movie has two genres. 30 source rows.

Primary key: `movie_id, genre_id`.

| Column | PostgreSQL type | Nullable | Reference / meaning |
| --- | --- | --- | --- |
| `movie_id` | `INTEGER` | No | FK → `movies.movie_id` |
| `genre_id` | `INTEGER` | No | FK → `genres.genre_id` |

## seats

Fixed seats, identified by auditorium, row, and seat number. 960 source rows.

Primary key: `seat_id`.

| Column | PostgreSQL type | Nullable | Reference / meaning |
| --- | --- | --- | --- |
| `seat_id` | `INTEGER` | No | Supplied ID; preserve this value. |
| `auditorium_id` | `INTEGER` | No | FK → `auditoriums.auditorium_id` |
| `row_label` | `VARCHAR(3)` | No |  |
| `seat_number` | `INTEGER` | No |  |

## showtimes

Scheduled movie performances and advertised ticket prices. 1,512 source rows.

Primary key: `showtime_id`.

| Column | PostgreSQL type | Nullable | Reference / meaning |
| --- | --- | --- | --- |
| `showtime_id` | `INTEGER` | No | Supplied ID; preserve this value. |
| `movie_id` | `INTEGER` | No | FK → `movies.movie_id` |
| `auditorium_id` | `INTEGER` | No | FK → `auditoriums.auditorium_id` |
| `show_date` | `DATE` | No | Local calendar date of the performance. |
| `start_time` | `TIME` | No | Local time, America/Indiana/Indianapolis. |
| `ticket_price` | `NUMERIC(8,2)` | No | Advertised price for the showtime; may change later. |

## customers

Fictional registered customers; some have no purchases. 6,000 source rows.

Primary key: `customer_id`.

| Column | PostgreSQL type | Nullable | Reference / meaning |
| --- | --- | --- | --- |
| `customer_id` | `INTEGER` | No | Supplied ID; preserve this value. |
| `first_name` | `VARCHAR(60)` | No |  |
| `last_name` | `VARCHAR(60)` | No |  |
| `email` | `VARCHAR(160)` | Yes; blank = NULL |  |
| `join_date` | `DATE` | No |  |
| `loyalty_tier` | `VARCHAR(20)` | No |  |

## employees

Fictional employees and their theater assignments. 15 source rows.

Primary key: `employee_id`.

| Column | PostgreSQL type | Nullable | Reference / meaning |
| --- | --- | --- | --- |
| `employee_id` | `INTEGER` | No | Supplied ID; preserve this value. |
| `location_id` | `INTEGER` | No | FK → `locations.location_id` |
| `first_name` | `VARCHAR(60)` | No |  |
| `last_name` | `VARCHAR(60)` | No |  |
| `role` | `VARCHAR(40)` | No |  |

## tickets

Individual tickets sold, with the seat, showtime, buyer if known, and historical price. 60,456 source rows.

Primary key: `ticket_id`.

| Column | PostgreSQL type | Nullable | Reference / meaning |
| --- | --- | --- | --- |
| `ticket_id` | `INTEGER` | No | Supplied ID; preserve this value. |
| `showtime_id` | `INTEGER` | No | FK → `showtimes.showtime_id` |
| `seat_id` | `INTEGER` | No | FK → `seats.seat_id` |
| `customer_id` | `INTEGER` | Yes; blank = NULL | FK → `customers.customer_id` |
| `price_paid` | `NUMERIC(8,2)` | No | Historical amount paid for this one ticket. |
| `purchased_at` | `TIMESTAMPTZ` | No | Ticket purchase instant, before the showtime. |

## concession_items

Concession catalog, current prices, and stock snapshots. 10 source rows.

Primary key: `item_id`.

| Column | PostgreSQL type | Nullable | Reference / meaning |
| --- | --- | --- | --- |
| `item_id` | `INTEGER` | No | Supplied ID; preserve this value. |
| `item_name` | `VARCHAR(80)` | No |  |
| `category` | `VARCHAR(40)` | No |  |
| `price` | `NUMERIC(8,2)` | No |  |
| `stock_quantity` | `INTEGER` | No | Current on-hand snapshot, not initial stock. |

## sales

Concession transactions; customers and employees may be missing for guests/unattributed sales. 6,000 source rows.

Primary key: `sale_id`.

| Column | PostgreSQL type | Nullable | Reference / meaning |
| --- | --- | --- | --- |
| `sale_id` | `INTEGER` | No | Supplied ID; preserve this value. |
| `customer_id` | `INTEGER` | Yes; blank = NULL | FK → `customers.customer_id` |
| `employee_id` | `INTEGER` | Yes; blank = NULL | FK → `employees.employee_id` |
| `sold_at` | `TIMESTAMPTZ` | No | Concession sale instant. |

## sale_items

Items within concession transactions, quantities, and historical unit prices. 18,000 source rows.

Primary key: `sale_id, item_id`.

| Column | PostgreSQL type | Nullable | Reference / meaning |
| --- | --- | --- | --- |
| `sale_id` | `INTEGER` | No | FK → `sales.sale_id` |
| `item_id` | `INTEGER` | No | FK → `concession_items.item_id` |
| `quantity` | `INTEGER` | No | Units sold on this sale line. |
| `unit_price` | `NUMERIC(8,2)` | No | Historical price per unit on this sale line. |

## Combined CSV

The header of `starlight_all_data.csv` is the authoritative column order for a
wide staging table. `record_type` is always present. Remaining columns are the
union of the 13 schemas above, with shared column names appearing once. A row's
record type determines which columns apply and which type rules to use. Blank
cells in unused columns are expected. Empty fields in nullable columns still
mean SQL NULL.
