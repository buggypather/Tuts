---
title: "Putting an API in front of PostgreSQL"
parent: Databases
nav_order: 2
---

# Putting an API in front of PostgreSQL

Apps (Android, iOS, web) shouldn't connect to PostgreSQL directly. They call an API over HTTPS, and the API talks to the database. That keeps the database password off users' devices and lets you control what each user can do.

There are two ways to get an API:

1. **Ready-made:** a tool that reads your database and creates the API for you.
2. **Write your own:** a small server in the language you like.

## 1. Ready-made API servers

| Tool | What you get | Good for |
|---|---|---|
| **PostgREST** | A REST API made from your tables and views. Permissions come from Postgres roles | The quickest way to a REST API, with no code |
| **Supabase** | Postgres plus a REST API (PostgREST), sign-in, file storage and realtime. Hosted, or self-host with Docker | Apps that want login and an API ready to go |
| **Hasura** | A GraphQL API with permissions you set in a web console | GraphQL fans |
| **PostGraphile** | A GraphQL API made from your schema (Node.js) | GraphQL with Postgres-native features |
| **pg_graphql** | A GraphQL API built into Postgres as an extension (Supabase uses it) | GraphQL with no extra server |

### Example: PostgREST in a few lines

```sql
-- In Postgres: a role the API uses for anonymous requests
CREATE ROLE web_anon NOLOGIN;
GRANT USAGE ON SCHEMA public TO web_anon;
GRANT SELECT ON products TO web_anon;
```

```
# postgrest.conf
db-uri = "postgres://authenticator:yourpassword@127.0.0.1:5432/sql_practice"
db-schemas = "public"
db-anon-role = "web_anon"
```

Then run `postgrest postgrest.conf`, and `GET http://127.0.0.1:3000/products` returns the products table as JSON. (The `authenticator` login role needs `GRANT web_anon TO authenticator;`.)

## 2. Write your own

Pick the language you already know. Each row is a framework plus the usual Postgres library for it.

| Language | Framework | Postgres library or ORM |
|---|---|---|
| JavaScript / TypeScript (Node.js) | Express, Fastify, NestJS | `pg` (node-postgres), Prisma, Drizzle |
| Python | FastAPI, Flask, Django | psycopg, SQLAlchemy, Django ORM |
| Kotlin / Java | Ktor, Spring Boot | JDBC, Exposed, Spring Data JPA |
| Go | net/http, Gin, Echo | pgx, sqlc |
| PHP | Laravel, Slim | PDO (`pdo_pgsql`), Eloquent |
| C# | ASP.NET Core | Npgsql, Entity Framework Core |
| Rust | Axum, Actix | sqlx, Diesel |

### Example: a tiny FastAPI server

```python
# pip install fastapi uvicorn "psycopg[binary]"
from fastapi import FastAPI
import psycopg

app = FastAPI()
DB = "postgresql://myuser:yourpassword@127.0.0.1:5432/sql_practice"

@app.get("/products")
def products(max_price: float = 1000):
    with psycopg.connect(DB) as conn:
        rows = conn.execute(
            "SELECT product_id, name, price FROM products WHERE price <= %s ORDER BY price",
            (max_price,),
        ).fetchall()
    return [{"id": r[0], "name": r[1], "price": float(r[2])} for r in rows]
```

Run it with `uvicorn main:app --port 8000`, then open `http://127.0.0.1:8000/products?max_price=20`.

### Example: the same in Node.js with Express

```js
// npm install express pg
const express = require("express");
const { Pool } = require("pg");

const pool = new Pool({ connectionString: "postgresql://myuser:yourpassword@127.0.0.1:5432/sql_practice" });
const app = express();

app.get("/products", async (req, res) => {
  const maxPrice = Number(req.query.max_price ?? 1000);
  const { rows } = await pool.query(
    "SELECT product_id, name, price FROM products WHERE price <= $1 ORDER BY price",
    [maxPrice]
  );
  res.json(rows);
});

app.listen(8000);
```

## Calling the API from an app

- **Android (Kotlin):** Retrofit or Ktor Client, with kotlinx.serialization or Moshi for the JSON.
- **iOS (Swift):** `URLSession` with `Codable`.
- **Web:** `fetch()`.

## Must-dos for any Postgres API

- **Use parameters, never string-building.** `WHERE price <= $1` with a value passed separately, not `"... <= " + input`. This blocks SQL injection.
- **Give the API its own limited role.** Grant only the tables and actions it needs, never the superuser.
- **Keep the password in an environment variable or secret store,** not in code you commit.
- **Use HTTPS** in front of the API when it leaves your own machine.
- **Pool connections** (the libraries above do it, or use PgBouncer), because each Postgres connection is costly.
- **Add sign-in** (JWT, sessions or a service like Supabase Auth) before exposing anything that isn't public.
