# Starlight Cinemas source data

This supplied, synthetic dataset matches the instructor reference seed.
It includes all records needed for both project parts. Do not load both the
individual files and the combined file; they contain the same records.

| File | Rows | Contents |
| --- | ---: | --- |
| [locations.csv](locations.csv) | 3 | Theater locations and their cities. |
| [auditoriums.csv](auditoriums.csv) | 12 | Four screens per location; capacity is the number of fixed seats. |
| [genres.csv](genres.csv) | 10 | Movie genre catalog. |
| [movies.csv](movies.csv) | 15 | Repertory movie catalog and scheduling details. |
| [movie_genres.csv](movie_genres.csv) | 30 | Movie-to-genre assignments; each movie has two genres. |
| [seats.csv](seats.csv) | 960 | Fixed seats, identified by auditorium, row, and seat number. |
| [showtimes.csv](showtimes.csv) | 1,512 | Scheduled movie performances and advertised ticket prices. |
| [customers.csv](customers.csv) | 6,000 | Fictional registered customers; some have no purchases. |
| [employees.csv](employees.csv) | 15 | Fictional employees and their theater assignments. |
| [tickets.csv](tickets.csv) | 60,456 | Individual tickets sold, with the seat, showtime, buyer if known, and historical price. |
| [concession_items.csv](concession_items.csv) | 10 | Concession catalog, current prices, and stock snapshots. |
| [sales.csv](sales.csv) | 6,000 | Concession transactions; customers and employees may be missing for guests/unattributed sales. |
| [sale_items.csv](sale_items.csv) | 18,000 | Items within concession transactions, quantities, and historical unit prices. |

**Combined file:** [starlight_all_data.csv](starlight_all_data.csv), 93,023 rows and 41 columns.

Each combined row has a `record_type` matching its destination table. Its other
columns hold that table's values; unused columns are blank. The individual files
are the most convenient source for writing SQL loading scripts.

The schedule covers **November 23, 2026–January 3, 2027** (42 consecutive days),
including all of December and the requested December 5 movie performances.
There are 3 locations, 12 auditoriums, and 80 seats per auditorium. The 60,456
rows in `tickets.csv` are individual ticket sales, not one attendance summary
per showtime. Calculate tickets sold with SQL; unsold showtimes have no ticket rows.

The movies include real titles used in a fictional repertory program. Customer
and employee records, purchases, prices, and schedules are synthetic course data.
Release dates and runtimes are supplied catalog values for this exercise.
Stock is a current snapshot, not starting stock before the historical sales.

**Format:** UTF-8, comma-delimited, one header row, LF line endings. Blank fields
mean SQL NULL. Keep the supplied numeric IDs unchanged. Timestamps include a UTC
offset; store them in the supplied TIMESTAMPTZ columns. Money uses decimal points
without currency symbols or thousands separators.

See [the data dictionary](../docs/DATA_DICTIONARY.md) and
[SQL population guide](../docs/POPULATING_WITH_SQL.md). Run
`python3 scripts/validate-data.py` to check the source files. This validates the
files; it does not load the database or check your assignment SQL.
