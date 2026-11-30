-- SQL practice set: a small online shop (5 tables).
-- Running it again resets the data to the starting state.
-- Engine: PostgreSQL.  Run:  psql -U postgres -d sql_practice -f shop-postgres.sql
-- (create the database first:  createdb -U postgres sql_practice)

DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS categories;

-- PostgreSQL: GENERATED ALWAYS AS IDENTITY numbers new rows automatically.

CREATE TABLE categories (
  category_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name        VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE products (
  product_id  INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name        VARCHAR(100) NOT NULL,
  category_id INT NOT NULL REFERENCES categories (category_id),
  price       DECIMAL(8,2) NOT NULL CHECK (price >= 0),
  stock       INT NOT NULL DEFAULT 0
);

CREATE TABLE customers (
  customer_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  first_name  VARCHAR(50) NOT NULL,
  last_name   VARCHAR(50) NOT NULL,
  city        VARCHAR(50) NOT NULL,
  joined_on   DATE NOT NULL
);

CREATE TABLE orders (
  order_id    INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  customer_id INT NOT NULL REFERENCES customers (customer_id),
  order_date  DATE NOT NULL,
  status      VARCHAR(20) NOT NULL
              CHECK (status IN ('pending', 'shipped', 'cancelled'))
);

CREATE TABLE order_items (
  order_id    INT NOT NULL REFERENCES orders (order_id),
  product_id  INT NOT NULL REFERENCES products (product_id),
  quantity    INT NOT NULL CHECK (quantity > 0),
  PRIMARY KEY (order_id, product_id)
);

INSERT INTO categories (name) VALUES
  ('Books'),
  ('Kitchen'),
  ('Outdoors'),
  ('Electronics');

INSERT INTO products (name, category_id, price, stock) VALUES
  ('SQL Pocket Guide',       1,  14.99, 25),
  ('Data Science Handbook',  1,  39.50,  8),
  ('Mystery at Midnight',    1,   9.99, 40),
  ('Chef Knife',             2,  45.00, 12),
  ('Coffee Grinder',         2,  29.95,  0),
  ('Silicone Spatula Set',   2,  12.50, 30),
  ('Camping Tent',           3, 129.00,  5),
  ('Water Bottle',           3,  18.75, 60),
  ('Hiking Socks',           3,  11.00, 75),
  ('Headlamp',               3,  24.99,  0),
  ('USB-C Cable',            4,   8.99, 90),
  ('Wireless Mouse',         4,  22.49, 18),
  ('Bluetooth Speaker',      4,  59.00,  7);

INSERT INTO customers (first_name, last_name, city, joined_on) VALUES
  ('Maria', 'Lopez',  'Austin',  '2024-03-15'),
  ('James', 'Chen',   'Denver',  '2024-07-02'),
  ('Aisha', 'Khan',   'Austin',  '2025-01-20'),
  ('Tom',   'Becker', 'Chicago', '2025-02-11'),
  ('Priya', 'Nair',   'Denver',  '2025-05-30'),
  ('Lucas', 'Moreau', 'Chicago', '2025-08-09'),
  ('Grace', 'Kim',    'Seattle', '2025-11-23'),
  ('Omar',  'Haddad', 'Austin',  '2026-01-05'),
  ('Sofia', 'Rossi',  'Seattle', '2026-04-17'),
  ('Ben',   'Walker', 'Denver',  '2026-06-28');

INSERT INTO orders (customer_id, order_date, status) VALUES
  (1, '2026-01-10', 'shipped'),
  (2, '2026-01-14', 'shipped'),
  (1, '2026-02-03', 'shipped'),
  (3, '2026-02-20', 'shipped'),
  (4, '2026-03-05', 'cancelled'),
  (5, '2026-03-18', 'shipped'),
  (2, '2026-04-02', 'shipped'),
  (6, '2026-04-25', 'shipped'),
  (3, '2026-05-09', 'shipped'),
  (7, '2026-05-21', 'pending'),
  (1, '2026-06-11', 'shipped'),
  (8, '2026-06-30', 'shipped'),
  (4, '2026-07-15', 'shipped'),
  (5, '2026-08-02', 'pending'),
  (6, '2026-08-19', 'shipped'),
  (2, '2026-09-07', 'shipped');

INSERT INTO order_items (order_id, product_id, quantity) VALUES
  (1, 1, 1), (1, 3, 2),
  (2, 7, 1), (2, 8, 2),
  (3, 2, 1), (3, 11, 3),
  (4, 4, 1), (4, 6, 1),
  (5, 13, 1),
  (6, 9, 3), (6, 8, 1),
  (7, 12, 1), (7, 11, 2),
  (8, 5, 1),
  (9, 1, 2), (9, 3, 1),
  (10, 13, 1), (10, 12, 1),
  (11, 7, 1),
  (12, 4, 1), (12, 9, 2),
  (13, 2, 1), (13, 1, 1),
  (14, 6, 2),
  (15, 8, 1), (15, 9, 2), (15, 11, 1),
  (16, 13, 1);
