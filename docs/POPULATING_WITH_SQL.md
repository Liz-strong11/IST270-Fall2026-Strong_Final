# Populate the project with SQL

Create the tables from the supplied design before loading records. The source
CSVs contain data, not completed assignment SQL. All files are UTF-8 CSV with
one header row, decimal points, ISO dates, and **empty fields for SQL NULL**.
`0` is a real value; it is not a missing value. Names and emails are fictional.

## Keep the source IDs

The CSVs use stable primary and foreign key IDs. Preserve those IDs during
loading so tickets still match the correct seats, showtimes, and customers.
Do not assign fresh IDs independently for each file. The complete data dictionary
lists each file's columns in order.

For `GENERATED ALWAYS AS IDENTITY` columns:

- PostgreSQL `COPY` can load the explicit IDs directly.
- `INSERT` statements with explicit IDs need `OVERRIDING SYSTEM VALUE`.
- After loading, advance each identity sequence so new inserts do not collide
  with loaded IDs. Do this for every single-column identity key, not the two
  composite-key association tables.

## Example: staging one source file

Here is one loading pattern for `locations`. Adapt it for the remaining tables
and include the resulting work in your `sql/data.sql` script.

```sql
BEGIN;

CREATE TEMP TABLE source_locations (
  location_id integer,
  location_name text,
  city text
);

COPY source_locations (location_id, location_name, city)
FROM '/project-data/locations.csv'
WITH (FORMAT csv, HEADER true, NULL '');

INSERT INTO locations (location_id, location_name, city)
OVERRIDING SYSTEM VALUE
SELECT location_id, location_name, city
FROM source_locations
ORDER BY location_id;

-- This source file supplies IDs 1, 2, and 3; the next generated ID is 4.
ALTER TABLE locations
  ALTER COLUMN location_id RESTART WITH 4;

DROP TABLE source_locations;
COMMIT;
```

For another table, inspect its largest loaded ID (for example,
`SELECT MAX(customer_id) FROM customers;`) and restart that identity column at
one more than that value. The fixed locations example uses 4 because its largest
CSV ID is 3. You do not need arrays or a generated series to invent source rows.

`/project-data` is a read-only mount in the PostgreSQL container, so this
server-side `COPY` works from the pgAdmin Query Tool or from `psql`. It uses the
same files you see in `data/` in the editor. You do not need to upload them to
pgAdmin or use the Import/Export dialog.

As an alternative, `psql` supports client-side `\copy` from `data/locations.csv`.
That is a **psql command**, not a SQL statement; pgAdmin Query Tool cannot run it.
Use server-side `COPY` in scripts you want to run in either client.

## Suggested load order

1. `locations`, `genres`, `movies`, `customers`, `concession_items`
2. `auditoriums`, `employees`, `movie_genres`
3. `seats`, `showtimes`
4. `tickets`, `sales`
5. `sale_items`

Preserve `tickets.price_paid` and `sale_items.unit_price`: they are historical
purchase prices. Changing a current advertised price must not rewrite history.
A blank customer ID represents a guest; a blank employee ID is allowed on a sale.

## If you prefer the combined CSV

`starlight_all_data.csv` includes all source rows exactly once. It has a
`record_type` column plus the union of all table columns. Each row uses only
the columns for its own table; all other cells are blank. A row such as
`record_type=tickets` belongs in `tickets`.

One approach is to create a staging table with all combined CSV columns as
`text`, load it with `COPY`, then write a separate `INSERT ... SELECT` for
each destination table, filtering by `record_type` and casting columns to
the required types. Treat blanks as NULL. Preserve IDs and reseed identity
sequences as above. Use the column order shown in the combined CSV header.
The individual CSVs are simpler if you do not want a wide staging table.

## Verify your load

Write SQL to compare row counts with `data/README.md`, then verify that:

- Every auditorium has exactly its stated number of seats.
- Every ticket seat belongs to that showtime's auditorium.
- Seats are not sold twice for a showtime.
- Scheduled performances in an auditorium do not overlap.
- Every concession sale has at least one sale-item line.
- All supplied primary and foreign keys are consistent.

The database is not automatically populated on startup. Re-running environment
setup preserves your tables and rows. You control when to reset or load data.
