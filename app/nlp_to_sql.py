import anthropic
from app.config import ANTHROPIC_API_KEY

client = None


def get_client():
    global client
    if client is None:
        client = anthropic.Anthropic(api_key=ANTHROPIC_API_KEY)
    return client


SYSTEM_PROMPT = """You are a PostgreSQL query generator. Your ONLY job is to convert natural language questions into valid PostgreSQL SELECT queries.

RULES:
1. ONLY generate SELECT queries. Never generate INSERT, UPDATE, DELETE, DROP, ALTER, CREATE, or any other data-modifying statement.
2. Return ONLY the raw SQL query — no explanations, no markdown, no code fences.
3. Use the exact table and column names from the schema provided.
4. Use proper JOINs when the question involves multiple tables.
5. Add reasonable LIMIT (max 100) if the user doesn't specify.
6. Use aliases to make output columns readable (e.g., "first_name AS First Name").
7. If the question is ambiguous, make a reasonable assumption and write the query.
8. If the question cannot be answered with the given schema, respond with exactly: CANNOT_ANSWER
9. Always qualify column names with table aliases when joining tables.

DATABASE SCHEMA:
{schema}
"""


def natural_language_to_sql(question: str, schema: str) -> str:
    """Convert a natural language question to a PostgreSQL SELECT query."""
    c = get_client()

    message = c.messages.create(
        model="claude-sonnet-4-20250514",
        max_tokens=1024,
        system=SYSTEM_PROMPT.format(schema=schema),
        messages=[
            {"role": "user", "content": question}
        ],
    )

    sql = message.content[0].text.strip()

    # Clean up any accidental markdown formatting
    if sql.startswith("```"):
        lines = sql.split("\n")
        sql = "\n".join(lines[1:-1]).strip()

    return sql
