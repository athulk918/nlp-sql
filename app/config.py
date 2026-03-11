import os

# All config comes from environment variables (set in docker-compose.yml or .env)
ANTHROPIC_API_KEY = os.environ.get("ANTHROPIC_API_KEY", "")

PG_HOST = os.environ.get("PG_HOST", "localhost")
PG_PORT = os.environ.get("PG_PORT", "5432")
PG_DATABASE = os.environ.get("PG_DATABASE", "nlpsql_db")
PG_USER = os.environ.get("PG_USER", "nlpsql")
PG_PASSWORD = os.environ.get("PG_PASSWORD", "nlpsql123")

APP_PORT = int(os.environ.get("APP_PORT", "8000"))
