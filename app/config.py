import os
from dotenv import load_dotenv

load_dotenv()

DATABASE_URL = os.getenv("DATABASE_URL", "postgresql://nlpsql:nlpsql123@localhost:5432/nlpsql_db")
ANTHROPIC_API_KEY = os.getenv("ANTHROPIC_API_KEY", "")
APP_ENV = os.getenv("APP_ENV", "development")
APP_PORT = int(os.getenv("APP_PORT", "8000"))
