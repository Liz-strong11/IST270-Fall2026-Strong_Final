# IST 270 Final Project: Starlight Cinemas

Build a movie-theater database from the supplied design, populate it with SQL,
and answer the 15 business questions. All tools run in GitHub Codespaces.
See Brightspace for the full assignments, grading rubrics, and deadlines.

## 1. Create your own repository

1. Click **Use this template → Create a new repository** at the top of this repository.
2. Name your copy `IST270-Fall2026-YourLastName`, replacing `YourLastName`.
3. In **your copy**, select **Code → Codespaces → Create codespace on main**.
4. Wait for setup to finish. PostgreSQL, pgAdmin, and command-line tools are configured automatically.

If pgAdmin does not open automatically, use the Codespace **Ports** panel and
open port **5050** in your browser. Keep its visibility **Private**.

## 2. Open the database in pgAdmin

| What | Value |
| --- | --- |
| pgAdmin email | `student@ist270.edu` |
| pgAdmin password | `ist270db` |
| Registered server | `Starlight Cinemas — Final Project` |
| PostgreSQL password (when asked) | `postgres` |
| Database | `starlight` |
| PostgreSQL host / port | `db` / `5432` |
| PostgreSQL user | `postgres` |

Expand **Servers → IST 270 → Starlight Cinemas — Final Project → Databases → starlight**.
Right-click **starlight** and choose **Query Tool**.
If the registered server is missing, register one using the host, port, user,
and database above. The host is `db`, rather than `localhost`, because the
services run in separate containers.

These shared credentials are for the isolated course practice environment.
The database starts **empty**. Setup does not create assignment tables, import
CSVs, or supply finished SQL answers.

## 3. Complete the two parts

**Part 1 — Database Implementation (30 points):** use the design packet from
Brightspace to write `sql/schema.sql`, `sql/data.sql`, and
`sql/verification.sql`. Include your two views and additional function/trigger.
Write your implementation report in `reports/`.

**Part 2 — SQL Queries and Presentation (45 points):** answer
[the 15 supplied questions](docs/QUESTIONS.md) in `sql/queries.sql`.
Prepare your report, slides, and recorded presentation as described in Brightspace.

## 4. Use the supplied data

- [Data guide and row counts](data/README.md)
- [Data dictionary](docs/DATA_DICTIONARY.md)
- [Populate tables using SQL](docs/POPULATING_WITH_SQL.md)
- `data/*.csv`: one complete source file per database table.
- `data/starlight_all_data.csv`: the same records in one combined CSV, with a
  `record_type` column indicating which table each record belongs to.

Use **either** the individual CSVs **or** the combined CSV as your source;
using both inserts the same records twice. Ticket sales are represented by
individual rows in `tickets.csv`; compute attendance with SQL. Auditorium
capacity appears in `auditoriums.csv`, with matching rows in `seats.csv`.

You do not need to invent movies, customers, or transactions. Your work is to
create the tables and write SQL that loads and verifies the supplied records.
SQL staging tables plus `INSERT ... SELECT` are a suitable way to populate
seats and showtimes programmatically from the source files.

## 5. Run and save your SQL

In the Codespace terminal, from the repository root:

```bash
psql -X -v ON_ERROR_STOP=1 -f sql/schema.sql
psql -X -v ON_ERROR_STOP=1 -f sql/data.sql
psql -X -v ON_ERROR_STOP=1 -f sql/verification.sql
psql -X -v ON_ERROR_STOP=1 -f sql/queries.sql
```

The terminal is already configured for `starlight`; typing `psql` also opens
an interactive session. In pgAdmin, open your SQL files or paste their contents
into the Query Tool connected to `starlight`.

Commit and push your SQL, reports, and slides regularly using Source Control.
Database changes alone are **not** saved to Git. Named Docker volumes retain
the database and pgAdmin settings across normal stops and rebuilds; deleting
the Codespace or its volumes can delete that runtime data. Your submitted SQL
must recreate your work from scratch.

## Troubleshooting

- **Services not ready:** wait a minute, then run `bash scripts/check-environment.sh`.
- **pgAdmin tab closed:** reopen port 5050 in the Ports panel.
- **Port 5050 shows a blank page or a 502 error:** the forwarded port was registered before pgAdmin was serving. In the Ports panel, change port 5050 from **Private** to **Public** and back to **Private**, then reload the tab.
- **Container configuration changed:** run **Codespaces: Rebuild Container** from the command palette.
- **CSV not found in pgAdmin:** server-side SQL uses `/project-data/locations.csv`
  (and the equivalent path for each other file), not a path on your own computer.
- **Duplicate IDs after loading:** load only once into empty tables, or use your
  own reset/rebuild script before retrying. See the SQL population guide.
- **No tables visible:** run your own schema script, then refresh **Schemas → public → Tables**.

## Environment references

This setup follows the [Development Containers specification](https://containers.dev/implementors/json_reference/)
and [pgAdmin container configuration](https://www.pgadmin.org/docs/pgadmin4/9.19/container_deployment.html).
The server uses PostgreSQL 16 and the pgAdmin image is pinned to version 9.19.
