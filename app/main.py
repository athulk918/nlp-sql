import json
from datetime import date, datetime
from decimal import Decimal

from fastapi import FastAPI, Request
from fastapi.responses import HTMLResponse, JSONResponse
from fastapi.staticfiles import StaticFiles
from fastapi.templating import Jinja2Templates

from app.config import ANTHROPIC_API_KEY
from app.database import get_schema_info, execute_readonly_query
from app.nlp_to_sql import natural_language_to_sql

app = FastAPI(title="NLP-SQL Converter", version="1.0.0")

app.mount("/static", StaticFiles(directory="app/static"), name="static")
templates = Jinja2Templates(directory="app/templates")

# Cache schema info so we don't fetch it on every request
_schema_cache = None


def get_schema():
    global _schema_cache
    if _schema_cache is None:
        _schema_cache = get_schema_info()
    return _schema_cache


class CustomEncoder(json.JSONEncoder):
    def default(self, obj):
        if isinstance(obj, Decimal):
            return float(obj)
        if isinstance(obj, (datetime, date)):
            return obj.isoformat()
        return super().default(obj)


@app.get("/", response_class=HTMLResponse)
async def index(request: Request):
    return templates.TemplateResponse("index.html", {"request": request})


@app.post("/api/query")
async def query(request: Request):
    body = await request.json()
    question = body.get("question", "").strip()

    if not question:
        return JSONResponse({"error": "Please enter a question."}, status_code=400)

    if not ANTHROPIC_API_KEY:
        return JSONResponse(
            {"error": "ANTHROPIC_API_KEY is not configured. Add it to your .env file."},
            status_code=500,
        )

    try:
        schema = get_schema()
    except Exception as e:
        return JSONResponse(
            {"error": f"Database connection failed: {str(e)}. Is PostgreSQL running?"},
            status_code=500,
        )

    try:
        sql = natural_language_to_sql(question, schema)
    except Exception as e:
        return JSONResponse(
            {"error": f"AI model error: {str(e)}"},
            status_code=500,
        )

    if sql == "CANNOT_ANSWER":
        return JSONResponse(
            {"error": "Sorry, I couldn't generate a query for that question with the available data."},
            status_code=400,
        )

    try:
        result = execute_readonly_query(sql)
    except ValueError as e:
        return JSONResponse({"error": str(e)}, status_code=400)
    except Exception as e:
        return JSONResponse(
            {"error": f"Query execution failed: {str(e)}", "sql": sql},
            status_code=500,
        )

    # Serialize with custom encoder to handle Decimal/datetime
    response_data = {
        "question": question,
        "sql": sql,
        "columns": result["columns"],
        "rows": result["rows"],
        "row_count": result["row_count"],
    }

    return JSONResponse(
        content=json.loads(json.dumps(response_data, cls=CustomEncoder))
    )


@app.get("/api/schema")
async def schema():
    try:
        info = get_schema()
        return JSONResponse({"schema": info})
    except Exception as e:
        return JSONResponse({"error": str(e)}, status_code=500)


@app.get("/api/health")
async def health():
    status = {"api": "ok", "database": "unknown", "ai_model": "unknown"}

    try:
        get_schema()
        status["database"] = "ok"
    except Exception:
        status["database"] = "error"

    status["ai_model"] = "ok" if ANTHROPIC_API_KEY else "no_api_key"

    return JSONResponse(status)
