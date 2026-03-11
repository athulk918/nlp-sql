# NLP-SQL Converter

Ask questions in plain English, get data from PostgreSQL. Uses Claude AI to convert natural language into read-only SQL queries, displays results in a tabular format.

## How It Works

```
 You type: "Show payment details for Alice Johnson"
                        |
                        v
              +-------------------+
              |   FastAPI Server  |   (app/main.py)
              +-------------------+
                        |
           1. Reads DB schema from PostgreSQL
                        |
                        v
              +-------------------+
              |   Claude AI API   |   (app/nlp_to_sql.py)
              +-------------------+
              |  Sends:           |
              |  - your question  |
              |  - DB schema      |
              |  Returns:         |
              |  - SQL query      |
              +-------------------+
                        |
           2. Executes the SQL (SELECT only)
                        |
                        v
              +-------------------+
              |   PostgreSQL      |   (Azure-hosted)
              +-------------------+
                        |
           3. Returns rows to browser
                        |
                        v
              +-------------------+
              |   Browser UI      |   (app/static + app/templates)
              +-------------------+
              |  Shows results    |
              |  in a table       |
              +-------------------+
```

## What You Need

1. **Docker** installed on your machine
2. **Anthropic API Key** from https://console.anthropic.com/
3. **PostgreSQL server** (Azure or any accessible PG server) with data in it

## Run It (Single Command)

```bash
docker build -t nlp-sql .

docker run -p 8000:8000 \
  -e ANTHROPIC_API_KEY="sk-ant-xxxxx" \
  -e PG_HOST="your-server.postgres.database.azure.com" \
  -e PG_PORT="5432" \
  -e PG_DATABASE="your_db_name" \
  -e PG_USER="your_username" \
  -e PG_PASSWORD="your_password" \
  nlp-sql
```

Open http://localhost:8000 — done.

## Seed Data (Optional)

If your database is empty, connect with psql and run:

```bash
psql "postgresql://user:pass@host:5432/dbname" -f sql/seed.sql
```

This creates demo tables: customers, products, orders, order_items, payments.

## Every File Explained

```
nlp-sql/
├── Dockerfile              # Builds the container image
├── requirements.txt        # Python packages to install
├── run.py                  # Entry point — starts the web server
├── app/
│   ├── __init__.py         # Makes app/ a Python package (empty)
│   ├── config.py           # Reads environment variables
│   ├── database.py         # Connects to PostgreSQL, runs queries
│   ├── nlp_to_sql.py       # Sends question to Claude AI, gets SQL back
│   ├── main.py             # FastAPI routes (glues everything together)
│   ├── static/
│   │   ├── style.css       # Dark-themed UI styling
│   │   └── script.js       # Frontend logic (send question, show table)
│   └── templates/
│       └── index.html      # The single HTML page
└── sql/
    └── seed.sql            # Demo data (run manually if DB is empty)
```

### File-by-File Breakdown

**`Dockerfile`** — Uses python:3.12-slim, installs dependencies, copies code, runs the server on port 8000.

**`requirements.txt`** — 5 packages:
- `fastapi` — web framework (handles HTTP requests)
- `uvicorn` — ASGI server (actually runs FastAPI)
- `psycopg2-binary` — PostgreSQL driver (talks to the database)
- `anthropic` — Claude AI SDK (sends questions, gets SQL)
- `jinja2` — template engine (renders the HTML page)

**`run.py`** — 3 lines. Imports uvicorn and starts the FastAPI app on port 8000.

**`app/config.py`** — Reads these environment variables:
- `ANTHROPIC_API_KEY` — your Claude API key
- `PG_HOST`, `PG_PORT`, `PG_DATABASE`, `PG_USER`, `PG_PASSWORD` — database connection

**`app/database.py`** — Two functions:
- `get_schema_info()` — queries `information_schema.columns` to get all table/column names and types. This schema text is sent to Claude so it knows what tables exist.
- `execute_readonly_query(sql)` — runs the SQL Claude generated. Safety checks: only allows SELECT, blocks INSERT/DELETE/DROP etc, 10-second timeout.

**`app/nlp_to_sql.py`** — The core logic. Sends a prompt to Claude containing:
- A system instruction: "you are a SQL generator, only return SELECT queries"
- The database schema (from `get_schema_info()`)
- The user's question
Claude returns raw SQL which gets executed against PostgreSQL.

**`app/main.py`** — FastAPI routes:
- `GET /` — serves the HTML page
- `POST /api/query` — receives `{"question": "..."}`, calls nlp_to_sql, runs the SQL, returns JSON with columns + rows
- `GET /api/health` — checks if DB and API key are working

**`app/static/style.css`** — Dark theme styling for the UI.

**`app/static/script.js`** — Frontend JavaScript:
- Takes input from the text box
- POSTs to `/api/query`
- Renders the SQL in a code block
- Renders the results as an HTML table

**`app/templates/index.html`** — Single page with an input box, suggestion chips, and result area.

**`sql/seed.sql`** — Creates 5 tables (customers, products, orders, order_items, payments) with sample data. Only needed if your DB is empty.

## Safety

- Only `SELECT` queries are allowed (enforced in code)
- Dangerous keywords (INSERT, DELETE, DROP, etc.) are blocked
- 10-second query timeout prevents runaway queries
