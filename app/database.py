import psycopg2
import psycopg2.extras
from app.config import PG_HOST, PG_PORT, PG_DATABASE, PG_USER, PG_PASSWORD


def get_connection():
    return psycopg2.connect(
        host=PG_HOST,
        port=PG_PORT,
        dbname=PG_DATABASE,
        user=PG_USER,
        password=PG_PASSWORD,
    )


def get_schema_info() -> str:
    """Read the live database schema and format it as text for the AI model."""
    conn = get_connection()
    try:
        with conn.cursor() as cur:
            cur.execute("""
                SELECT table_name, column_name, data_type, is_nullable
                FROM information_schema.columns
                WHERE table_schema = 'public'
                ORDER BY table_name, ordinal_position;
            """)
            rows = cur.fetchall()

            schema = {}
            for table, column, dtype, nullable in rows:
                if table not in schema:
                    schema[table] = []
                schema[table].append({"column": column, "type": dtype, "nullable": nullable})

            lines = []
            for table, columns in schema.items():
                lines.append(f"Table: {table}")
                for col in columns:
                    null_str = "NULL" if col["nullable"] == "YES" else "NOT NULL"
                    lines.append(f"  - {col['column']} ({col['type']}, {null_str})")
                lines.append("")

            return "\n".join(lines)
    finally:
        conn.close()


def execute_readonly_query(sql: str) -> dict:
    """Execute a read-only SQL query. Only SELECT is allowed."""
    stripped = sql.strip().lower()
    if not stripped.startswith("select"):
        raise ValueError("Only SELECT queries are allowed.")

    forbidden = ["insert", "update", "delete", "drop", "alter", "create",
                 "truncate", "grant", "revoke", "exec", "execute"]
    for word in forbidden:
        if f" {word} " in f" {stripped} " or stripped.startswith(f"{word} "):
            raise ValueError(f"Forbidden keyword detected: {word}")

    conn = get_connection()
    try:
        with conn.cursor() as cur:
            cur.execute("SET statement_timeout = '10s';")
            cur.execute(sql)
            rows = cur.fetchall()

            if not rows:
                return {"columns": [], "rows": [], "row_count": 0}

            columns = [desc[0] for desc in cur.description]
            data = [dict(zip(columns, row)) for row in rows]

            return {"columns": columns, "rows": data, "row_count": len(data)}
    finally:
        conn.close()
