---
title: "JOINs explained with one example"
parent: Databases
nav_order: 5
---

# JOINs explained with one example

A JOIN puts rows from two tables side by side, matched on a column they share. This article uses one example from start to finish: customers and their orders. All the queries were tested on SQLite, MariaDB and PostgreSQL and give the same rows on each.

It uses the practice shop database. If you haven't loaded it yet, see [Set up the practice database](first-10-sql-queries.html#set-up-the-practice-database).

## The two tables

`customers` has one row per person:

| customer_id | first_name | last_name | city |
|---|---|---|---|
| 1 | Maria | Lopez | Austin |
| 2 | James | Chen | Denver |
| ... | ... | ... | ... |
| 9 | Sofia | Rossi | Seattle |
| 10 | Ben | Walker | Denver |

`orders` has one row per order. It doesn't repeat the customer's name; it only stores their `customer_id`:

| order_id | customer_id | order_date |
|---|---|---|
| 1 | 1 | 2026-01-10 |
| 2 | 2 | 2026-01-14 |
| 3 | 1 | 2026-02-03 |

So order 3 belongs to customer 1, Maria. Storing the id instead of the name means a name is kept in one place only, and a change of name is one update. The price is that you need a JOIN to see the name and the order together.

## INNER JOIN: only rows that match

```sql
SELECT o.order_id, c.first_name, c.last_name, o.order_date
FROM orders AS o
JOIN customers AS c ON c.customer_id = o.customer_id
WHERE o.order_id <= 3
ORDER BY o.order_id;
```

| order_id | first_name | last_name | order_date |
|---|---|---|---|
| 1 | Maria | Lopez | 2026-01-10 |
| 2 | James | Chen | 2026-01-14 |
| 3 | Maria | Lopez | 2026-02-03 |

How to read it:

- `FROM orders AS o` starts from the orders table. `o` is a short nickname (an alias) so you can write `o.order_id` instead of `orders.order_id`.
- `JOIN customers AS c` brings in the customers table, nicknamed `c`.
- `ON c.customer_id = o.customer_id` is the matching rule: put each order next to the customer with the same id.

`JOIN` on its own means `INNER JOIN`. An inner join keeps only the pairs that match. Every order has a customer, so all 16 orders come back. But Sofia and Ben, who have never ordered, don't appear at all.

## LEFT JOIN: keep every row from the first table

To list every customer, including the ones with no orders, start from `customers` and use `LEFT JOIN`:

```sql
SELECT c.first_name, c.last_name, o.order_id
FROM customers AS c
LEFT JOIN orders AS o ON o.customer_id = c.customer_id
WHERE c.city IN ('Seattle', 'Denver')
ORDER BY c.customer_id, o.order_id;
```

| first_name | last_name | order_id |
|---|---|---|
| James | Chen | 2 |
| James | Chen | 7 |
| James | Chen | 16 |
| Priya | Nair | 6 |
| Priya | Nair | 14 |
| Grace | Kim | 10 |
| Sofia | Rossi | NULL |
| Ben | Walker | NULL |

`LEFT JOIN` keeps every row from the table on the left (the one after `FROM`), matched or not. Where there's no matching order, the order columns are `NULL`, which means "no value". SQLite's shell shows `NULL` as an empty cell.

Notice James appears three times. A JOIN gives one row per matching pair, so a customer with three orders becomes three rows.

## Find the rows with no match

That `NULL` is useful. To find customers who have never ordered, keep only the rows where the join found nothing:

```sql
SELECT c.first_name, c.last_name
FROM customers AS c
LEFT JOIN orders AS o ON o.customer_id = c.customer_id
WHERE o.order_id IS NULL;
```

This returns Sofia Rossi and Ben Walker. Use `IS NULL`, never `= NULL`. Nothing is ever equal to `NULL`, so `= NULL` returns no rows at all.

## Count orders per customer

```sql
SELECT c.first_name, COUNT(o.order_id) AS orders
FROM customers AS c
LEFT JOIN orders AS o ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.first_name
ORDER BY orders DESC, c.first_name;
```

James and Maria have 3 orders each, and Sofia and Ben have 0.

Count `o.order_id`, not `*`. `COUNT(*)` counts rows, and Sofia still has one row (the one full of `NULL`s), so she'd show 1 order. `COUNT(o.order_id)` skips `NULL`s and gives the right answer, 0.

## Where the condition goes matters

With a `LEFT JOIN`, a condition in `ON` and the same condition in `WHERE` give different results. Say you want each customer with their pending orders:

```sql
-- Condition in ON: every customer stays, pending orders are matched
SELECT c.first_name, o.order_id
FROM customers AS c
LEFT JOIN orders AS o
  ON o.customer_id = c.customer_id AND o.status = 'pending'
WHERE c.customer_id IN (5, 7, 9);
```

This returns Priya with order 14, Grace with order 10, and Sofia with `NULL`.

```sql
-- Condition in WHERE: customers without a pending order disappear
SELECT c.first_name, o.order_id
FROM customers AS c
LEFT JOIN orders AS o ON o.customer_id = c.customer_id
WHERE o.status = 'pending' AND c.customer_id IN (5, 7, 9);
```

This returns only Priya and Grace. `WHERE` runs after the join, and Sofia's `NULL` status isn't `'pending'`, so her row is dropped. The query has quietly become an inner join.

A rule of thumb: conditions about the right-hand table go in `ON`; conditions about the left-hand table go in `WHERE`.

## RIGHT and FULL joins

- **RIGHT JOIN** is a LEFT JOIN seen from the other side: it keeps every row of the second table. You can always swap the two tables and use `LEFT JOIN` instead, which most people find easier to read.
- **FULL OUTER JOIN** keeps every row from both tables, matched or not.

| | INNER | LEFT | RIGHT | FULL |
|---|---|---|---|---|
| SQLite | Yes | Yes | 3.39.0 and newer | 3.39.0 and newer |
| MariaDB | Yes | Yes | Yes | No (a syntax error). Combine a LEFT and a RIGHT join with `UNION` instead. |
| PostgreSQL | Yes | Yes | Yes | Yes |

## Joining more than two tables

Add one `JOIN ... ON ...` for each table. Here's what was in order 1, with the customer's name and each product's name:

```sql
SELECT o.order_id, c.first_name, p.name, oi.quantity
FROM orders AS o
JOIN customers   AS c  ON c.customer_id = o.customer_id
JOIN order_items AS oi ON oi.order_id   = o.order_id
JOIN products    AS p  ON p.product_id  = oi.product_id
WHERE o.order_id = 1
ORDER BY p.name;
```

| order_id | first_name | name | quantity |
|---|---|---|---|
| 1 | Maria | Mystery at Midnight | 2 |
| 1 | Maria | SQL Pocket Guide | 1 |

Each `ON` links the new table to one already in the query, following the ids from table to table.

## Mistakes to watch for

- **Forgetting the `ON`.** SQLite and MariaDB will run a `JOIN` with no `ON` and pair every row with every row (10 customers x 16 orders = 160 rows). PostgreSQL refuses it with a syntax error.
- **Ambiguous column names.** Both tables have `customer_id`, so a bare `customer_id` in `SELECT` is an error. Write `c.customer_id` or `o.customer_id`.
- **Surprise duplicates.** If a result has more rows than you expected, one row on the left matched several on the right, as James did above.

## Sources

- [PostgreSQL tutorial: Joins Between Tables](https://www.postgresql.org/docs/current/tutorial-join.html)
- [SQLite: SELECT](https://www.sqlite.org/lang_select.html) (join operators)
- [SQLite Release 3.39.0](https://sqlite.org/releaselog/3_39_0.html) (adds RIGHT and FULL OUTER JOIN)
- [MariaDB: Joining Tables with JOIN Clauses](https://mariadb.com/docs/server/mariadb-quickstart-guides/mariadb-join-guide)
- [MariaDB: JOIN Syntax](https://mariadb.com/docs/server/reference/sql-statements/data-manipulation/selecting-data/joins/join-syntax)
