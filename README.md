# NLP-SQL Converter

Ask questions in plain English and get data from PostgreSQL. Uses Claude AI to convert natural language into read-only SQL queries, then displays results in a clean tabular format.

Built as a hackathon project.

## Architecture

```
User Question (English)
       |
       v
  Claude AI Model  ──>  Generates SELECT query
       |
       v
  PostgreSQL (Azure / Local)
       |
       v
  Tabular Results in Browser
```

**Stack:** Python, FastAPI, Anthropic Claude API, PostgreSQL, Vanilla JS

## Quick Start (Local Development)

### Prerequisites

- Python 3.10+
- Docker Desktop (for local PostgreSQL)
- Anthropic API key

### 1. Clone & Install

```bash
cd nlp-sql
python -m venv .venv
source .venv/bin/activate   # Windows: .venv\Scripts\activate
pip install -r requirements.txt
```

### 2. Configure Environment

```bash
cp .env.example .env
# Edit .env and add your ANTHROPIC_API_KEY
```

### 3. Start PostgreSQL (Docker)

```bash
docker compose up -d
```

This starts PostgreSQL on port 5432 and seeds it with demo data (customers, orders, products, payments).

### 4. Run the App

```bash
python run.py
```

Open http://localhost:8000

### 5. Try These Queries

- "Show all payment details"
- "Who are the top 5 customers by total spending?"
- "What products were ordered by Bob Smith?"
- "Monthly revenue breakdown"
- "Show pending orders with customer names"
- "Which payment method is most popular?"

## Azure PostgreSQL Setup

### Step 1: Create Azure Database for PostgreSQL

1. Go to [Azure Portal](https://portal.azure.com)
2. Create a resource > "Azure Database for PostgreSQL Flexible Server"
3. Configure:
   - **Server name:** choose a unique name (e.g., `nlpsql-server`)
   - **Region:** pick one close to you
   - **PostgreSQL version:** 16
   - **Compute:** Burstable B1ms (cheapest, fine for demo)
   - **Storage:** 32 GB
   - **Authentication:** PostgreSQL authentication
   - **Admin username:** `nlpsqladmin`
   - **Password:** choose a strong password
4. Networking: Allow public access + add your client IP
5. Review + Create

### Step 2: Connect & Seed Data

```bash
# Install psql if you don't have it
# Connect to Azure PostgreSQL
psql "postgresql://nlpsqladmin:<password>@<server-name>.postgres.database.azure.com:5432/postgres?sslmode=require"

# Create database
CREATE DATABASE nlpsql_db;
\c nlpsql_db

# Run seed script
\i sql/seed.sql
```

### Step 3: Update .env

```
DATABASE_URL=postgresql://nlpsqladmin:<password>@<server-name>.postgres.database.azure.com:5432/nlpsql_db?sslmode=require
```

## Getting an Anthropic API Key

1. Go to [console.anthropic.com](https://console.anthropic.com/)
2. Sign up / Sign in
3. Go to **API Keys** in the sidebar
4. Click **Create Key**
5. Copy the key and paste it into your `.env` file as `ANTHROPIC_API_KEY`

New accounts get $5 in free credits.

## Database Schema

| Table | Description |
|-------|-------------|
| `customers` | Customer profiles (name, email, city) |
| `products` | Product catalog (name, category, price, stock) |
| `orders` | Orders with status and amounts |
| `order_items` | Line items linking orders to products |
| `payments` | Payment records with method and status |

## Safety

- Only `SELECT` queries are allowed (enforced at code level)
- Query timeout set to 10 seconds
- Forbidden keywords (INSERT, UPDATE, DELETE, DROP, etc.) are blocked
