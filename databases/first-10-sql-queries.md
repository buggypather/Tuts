---
title: "Your first 10 SQL queries"
parent: Databases
nav_order: 4
---

# Your first 10 SQL queries

Ten small queries that cover most of what you'll type in your first weeks of SQL. They all run on a tiny online shop database, and every one was tested on SQLite, MariaDB and PostgreSQL. Where the three disagree, it says so.

## Set up the practice database

The shop has five tables: `categories`, `products`, `customers`, `orders` and `order_items`. Download the file for your database, then load it:

- **SQLite:** [shop-sqlite.sql](downloads/shop-sqlite.sql)
  ```
  sqlite3 shop.db
  .read shop-sqlite.sql
  .mode box
  .headers on
  ```
- **MariaDB:** [shop-mariadb.sql](downloads/shop-mariadb.sql). It makes a database called `sql_practice`.
  ```
  mariadb -u root -p < shop-mariadb.sql
  mariadb -u root -p sql_practice
  ```
  On Termux, leave out `-u root -p`.
- **PostgreSQL:** [shop-postgres.sql](downloads/shop-postgres.sql)
  ```
  createdb -U postgres sql_practice
  psql -U postgres -d sql_practice -f shop-postgres.sql
  psql -U postgres -d sql_practice
  ```

Running a file again resets the data, so you can't break anything for good.

## 1. See everything in a table

```sql
SELECT * FROM categories;
```

`*` means "every column". Every statement ends with a semicolon, and SQL keywords aren't case sensitive (`select` works too). Writing them in capitals just makes queries easier to read.

Without an `ORDER BY` (query 6), the database returns rows in whatever order is handy for it. In our tests MariaDB listed the categories alphabetically while the others listed them by id. Never count on the order unless you ask for one.

## 2. Pick columns, and do maths on them

```sql
SELECT name, price FROM products;

SELECT name, price * stock AS stock_value
FROM products;
```

List the columns you want, separated by commas. You can also calculate new columns, and `AS` gives a column a name.

SQLite shows `39.5` where MariaDB and PostgreSQL show `39.50`. SQLite stores `DECIMAL` columns as ordinary numbers, so trailing zeros disappear. The value is the same.

## 3. Filter rows with WHERE

```sql
SELECT name, price
FROM products
WHERE price < 15;
```

`WHERE` keeps only the rows where the condition is true. The comparisons are `=`, `<>` (not equal), `<`, `>`, `<=` and `>=`. Text goes in single quotes: `WHERE city = 'Austin'`.

## 4. Combine conditions with AND, OR and IN

```sql
SELECT name, price, stock
FROM products
WHERE category_id = 3 AND stock > 0;

SELECT first_name, city
FROM customers
WHERE city IN ('Austin', 'Seattle');
```

`AND` needs both conditions to be true, `OR` needs either. `IN (...)` is a short way to write several `OR`s on one column. When you mix `AND` and `OR`, add brackets so the database groups them the way you mean.

## 5. Search text with LIKE

```sql
SELECT name
FROM products
WHERE name LIKE '%set%';
```

In a `LIKE` pattern, `%` matches any run of characters and `_` matches exactly one.

This is where the three databases differ most:

| Database | Does `'%set%'` find "Silicone Spatula **Set**"? |
|---|---|
| SQLite | Yes. `LIKE` ignores case for plain English letters. |
| MariaDB | Yes, with the usual default collations (the `_ci` at the end of a collation's name means "case insensitive"). |
| PostgreSQL | No, `LIKE` is case sensitive. Use `ILIKE '%set%'`, or `LOWER(name) LIKE '%set%'`, which works everywhere. |

## 6. Sort with ORDER BY, and keep the top few with LIMIT

```sql
SELECT name, price
FROM products
ORDER BY price DESC
LIMIT 3;
```

`ORDER BY` sorts the result. `ASC` (smallest first) is the default, and `DESC` reverses it. `LIMIT 3` keeps only the first three rows. All three databases accept `LIMIT`. PostgreSQL also knows the standard spelling, `FETCH FIRST 3 ROWS ONLY`.

## 7. Remove duplicates with DISTINCT

```sql
SELECT DISTINCT city
FROM customers
ORDER BY city;
```

Ten customers live in only four cities. `DISTINCT` shows each city once.

## 8. Summarize with COUNT, MIN, MAX and AVG

```sql
SELECT COUNT(*)            AS products,
       MIN(price)          AS cheapest,
       MAX(price)          AS dearest,
       ROUND(AVG(price), 2) AS average
FROM products;
```

These are aggregate functions: they turn many rows into one. `COUNT(*)` counts rows, and `SUM(...)` adds a column up. `ROUND(x, 2)` keeps two decimal places. The answer is the same on all three: 13 products, 8.99, 129 and 32.78.

## 9. Summarize per group with GROUP BY

```sql
SELECT city, COUNT(*) AS customers
FROM customers
GROUP BY city
ORDER BY customers DESC, city;
```

`GROUP BY city` makes one group per city, and `COUNT(*)` counts inside each group. Every column in the `SELECT` list should either be in the `GROUP BY` or be inside an aggregate function. PostgreSQL insists on it; SQLite and MariaDB may let you break the rule and quietly pick a value for you, which is rarely what you want.

## 10. Filter groups with HAVING

```sql
SELECT city, COUNT(*) AS customers
FROM customers
GROUP BY city
HAVING COUNT(*) >= 3
ORDER BY city;
```

`WHERE` filters rows before they're grouped. `HAVING` filters the groups afterwards, so it can use `COUNT(*)` and the other aggregates. This returns Austin and Denver, with three customers each.

## The order of the parts

When you write a full query, the parts always come in this order:

```sql
SELECT    columns
FROM      table
WHERE     row filter
GROUP BY  columns
HAVING    group filter
ORDER BY  columns
LIMIT     number;
```

You can leave out any part except `SELECT`, but the ones you keep stay in this order.

## Try these yourself

1. Which products are out of stock? (Hint: `stock = 0`. You should get the Coffee Grinder and the Headlamp.)
2. How many orders has each status? (Hint: `GROUP BY status` on the `orders` table.)
3. Which customers joined in 2025? (Hint: dates are stored as `'YYYY-MM-DD'`, so `BETWEEN '2025-01-01' AND '2025-12-31'` works on all three.)

When you want to see a customer's name next to their order, you need two tables at once. That's the next article, [JOINs explained with one example](joins-explained.html).

## Sources

- [SQLite: SELECT](https://www.sqlite.org/lang_select.html)
- [PostgreSQL tutorial: Aggregate Functions](https://www.postgresql.org/docs/current/tutorial-agg.html) (explains `WHERE` versus `HAVING`)
- [PostgreSQL: SELECT](https://www.postgresql.org/docs/current/sql-select.html)
- [SQLite: Command Line Shell](https://sqlite.org/cli.html) (`.read` and `.mode`)
