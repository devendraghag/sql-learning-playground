4-- PostgreSQL practice queries for the retail_store_practice schema.
-- Compatible with PostgreSQL 12+ unless a section says otherwise.
-- Run the setup script you supplied first. Select individual examples to run.
-- DDL/DML examples below are comments so this file is safe to run as-is.
SET SEARCH_PATH TO retail_store_practice, PUBLIC;

-- 1. SQL BASICS (1-10)
SELECT customer_id,
       customer_name,
       city
FROM   customers;                 -- SELECT specific columns
SELECT *
FROM   customers;                                               -- SELECT *
SELECT   DISTINCT city
FROM     customers
ORDER BY city;                     -- DISTINCT
SELECT   DISTINCT ON (city) city,
                            customer_name,
                            signup_date
FROM     customers
ORDER BY city,
         signup_date DESC NULLS LAST;             -- PostgreSQL DISTINCT ON
SELECT customer_name AS NAME,
       city          AS home_city
FROM   customers;        -- column aliases
SELECT c.customer_name,
       o.order_id
FROM   customers AS c
       JOIN orders AS o
       ON o.customer_id = c.customer_id;                     -- table aliases
SELECT product_name,
       price,
       price * 1.18 AS price_with_tax
FROM   products; -- expressions
SELECT 'Retail practice' AS dataset,
       2026              AS practice_year;             -- constants
SELECT product_name,
       price + 100    AS increased,
       price - 100    AS REDUCED,
       price * 2      AS doubled,
       price / 2      AS halved,
       product_id % 2 AS parity
FROM   products;                                                         -- arithmetic

-- 2. FILTERING AND CONDITIONAL OPERATORS (11-24)
SELECT *
FROM   products
WHERE  price > 2000;
SELECT *
FROM   products
WHERE  price >= 1000
       AND stock > 0;
SELECT *
FROM   customers
WHERE  city = 'Mumbai'
       OR city = 'Pune';
SELECT *
FROM   orders
WHERE  NOT status = 'Cancelled';
SELECT *
FROM   products
WHERE  price = 799
       OR price <> 799
       OR price != 799
       OR price > 799
       OR price < 799
       OR price >= 799
       OR price <= 799;       -- comparison operators
SELECT *
FROM   customers
WHERE  city IN ('Mumbai', 'Delhi');
SELECT *
FROM   customers
WHERE  city NOT IN ('Mumbai', 'Delhi');
SELECT *
FROM   products
WHERE  price BETWEEN 500 AND 1500;
SELECT *
FROM   products
WHERE  price NOT BETWEEN 500 AND 1500;
SELECT *
FROM   orders
WHERE  employee_id IS NULL;
SELECT *
FROM   orders
WHERE  employee_id IS NOT NULL;
SELECT *
FROM   customers
WHERE  city IS DISTINCT FROM 'Mumbai';         -- NULL-safe inequality
SELECT *
FROM   customers
WHERE  city IS NOT DISTINCT FROM 'Mumbai';     -- NULL-safe equality
SELECT *
FROM   customers
WHERE  ( city = 'Mumbai'
         OR city = 'Pune' )
       AND signup_date >= DATE '2025-04-01';

-- 3. WILDCARDS AND PATTERN MATCHING (25-36)
SELECT *
FROM   customers
WHERE  customer_name LIKE 'A%';                 -- case-sensitive
SELECT *
FROM   customers
WHERE  customer_name NOT LIKE 'A%';
SELECT *
FROM   customers
WHERE  customer_name ILIKE 'a%';                -- case-insensitive (PostgreSQL)
SELECT *
FROM   customers
WHERE  customer_name NOT ILIKE 'a%';
SELECT *
FROM   products
WHERE  product_name LIKE '%Book%';                -- % = zero or more chars
SELECT *
FROM   products
WHERE  product_name LIKE '____';                  -- _ = exactly one char
SELECT *
FROM   products
WHERE  product_name LIKE '%\_%' ESCAPE '\';     -- literal underscore
SELECT *
FROM   products
WHERE  product_name SIMILAR TO '%(Book|Guide)%';
SELECT *
FROM   customers
WHERE  customer_name ~ '^[AS]';                  -- case-sensitive regex
SELECT *
FROM   customers
WHERE  customer_name ~* '^[as]';                 -- case-insensitive regex
SELECT *
FROM   customers
WHERE  customer_name !~ '^A';
SELECT *
FROM   customers
WHERE  customer_name !~* '^a';
SELECT *
FROM   products
WHERE  product_name LIKE 'Wireless%';             -- starts with
SELECT *
FROM   products
WHERE  product_name LIKE '%Bottle';              -- ends with
SELECT *
FROM   products
WHERE  product_name ILIKE '%cable%';              -- contains

-- 4. SORTING AND LIMITING RESULTS (37-50)
SELECT   *
FROM     products
ORDER BY price;                                  -- ORDER BY, ASC default
SELECT   *
FROM     products
ORDER BY price ASC;
SELECT   *
FROM     products
ORDER BY price DESC;
SELECT   *
FROM     products
ORDER BY category_id ASC,
         price DESC;            -- multiple columns
SELECT   *
FROM     orders
ORDER BY employee_id NULLS FIRST;
SELECT   *
FROM     orders
ORDER BY employee_id NULLS LAST;
SELECT   product_name,
         quantity
FROM     products p
         JOIN order_items oi
         ON oi.product_id = p.product_id
ORDER BY oi.quantity * oi.unit_price DESC;                              -- expression
SELECT   *
FROM     products
ORDER BY price DESC LIMIT 5;
SELECT   *
FROM     products
ORDER BY price LIMIT 5 OFFSET 5;
SELECT   *
FROM     products
ORDER BY product_id LIMIT 10 OFFSET 10;          -- pagination page 2
SELECT   *
FROM     products
ORDER BY price DESC FETCH FIRST 5 ROWS ONLY;
SELECT   *
FROM     products
ORDER BY price DESC FETCH NEXT 5 ROWS ONLY;
-- FETCH WITH TIES requires PostgreSQL 13 or later.
SELECT   *
FROM     products
ORDER BY price DESC FETCH FIRST 3 ROWS WITH TIES;

-- PostgreSQL TOP-N equivalent: SELECT ... ORDER BY ... LIMIT n (or FETCH FIRST n ROWS ONLY).
SELECT   *
FROM     (SELECT p.*,
                 Row_number() OVER (PARTITION BY category_id ORDER BY price DESC) AS rn
          FROM   products p) ranked
WHERE    rn <= 2
ORDER BY category_id,
         rn; -- top 2 per category

-- 5. AGGREGATE FUNCTIONS (51-65)
SELECT Count(*)           AS all_orders,
       Count(employee_id) AS assigned_orders
FROM   orders;
SELECT Count(DISTINCT city) AS distinct_cities
FROM   customers;
SELECT Sum(quantity) AS units_sold
FROM   order_items;
SELECT Avg(price) AS average_price
FROM   products;
SELECT Min(price) AS lowest_price,
       Max(price) AS highest_price
FROM   products;
SELECT Round(Avg(price), 2) AS rounded_average
FROM   products;
SELECT Coalesce(employee_id, 0) AS employee_or_zero
FROM   orders;
SELECT Nullif(stock, 0) AS nonzero_stock
FROM   products;
SELECT Sum(DISTINCT quantity) AS sum_of_distinct_quantities
FROM   order_items;
SELECT Count(*) FILTER (WHERE status = 'Delivered') AS delivered,
       Count(*) FILTER (WHERE status = 'Cancelled') AS cancelled
FROM   orders;
SELECT Count(CASE
               WHEN status = 'Delivered'
               THEN 1
             END) AS delivered,
       Count(CASE
               WHEN status = 'Pending'
               THEN 1
             END) AS pending
FROM   orders;

-- Aggregates ignore NULL inputs, except COUNT(*), which counts rows.
SELECT Count(employee_id),
       Sum(employee_id),
       Avg(employee_id),
       Min(employee_id),
       Max(employee_id)
FROM   orders;

-- Empty input: COUNT returns 0; SUM/AVG/MIN/MAX return NULL.
SELECT Count(*),
       Sum(price),
       Avg(price),
       Min(price),
       Max(price)
FROM   products
WHERE  price < 0;

-- 6. GROUP BY AND HAVING (66-78)
SELECT   city,
         Count(*)
FROM     customers
GROUP BY city;
SELECT   city,
         signup_date,
         Count(*)
FROM     customers
GROUP BY city,
         signup_date;
SELECT   city,
         Count(*)
FROM     customers
GROUP BY city;
SELECT   c.category_name,
         Sum(oi.quantity * oi.unit_price) AS sales
FROM     categories c
         JOIN products p USING (category_id)
         JOIN order_items oi USING (product_id)
GROUP BY c.category_name;
SELECT   category_id,
         Avg(price)
FROM     products
GROUP BY category_id;
SELECT   category_id,
         Min(price),
         Max(price)
FROM     products
GROUP BY category_id;
SELECT   city,
         Count(*)
FROM     customers
GROUP BY city
HAVING   Count(*) > 1;
SELECT   city,
         Count(*)
FROM     customers
WHERE    signup_date >= DATE '2025-04-01'
GROUP BY city
HAVING   Count(*) > 1;                                      -- WHERE rows, HAVING groups
SELECT   city,
         Count(*) AS n
FROM     customers
GROUP BY city
HAVING   Count(*) >= 2
ORDER BY n DESC;
SELECT   c.customer_id,
         c.customer_name,
         Sum(oi.quantity * oi.unit_price) AS spend
FROM     customers c
         JOIN orders o USING (customer_id)
         JOIN order_items oi USING (order_id)
GROUP BY c.customer_id,
         c.customer_name
HAVING   Sum(oi.quantity * oi.unit_price) > 2000;
SELECT   city,
         status,
         Count(*)
FROM     customers c
         JOIN orders o USING (customer_id)
GROUP BY GROUPING SETS ((city, status), (city), ());                    -- grouping sets
SELECT   city,
         status,
         Count(*)
FROM     customers c
         JOIN orders o USING (customer_id)
GROUP BY ROLLUP (city, status);
SELECT   city,
         status,
         Count(*)
FROM     customers c
         JOIN orders o USING (customer_id)
GROUP BY CUBE (city, status);

-- 7. SQL JOINS (79-98)
SELECT c.customer_name,
       o.order_id
FROM   customers c
       INNER JOIN orders o USING (customer_id);
SELECT c.customer_name,
       o.order_id
FROM   customers c
       LEFT OUTER JOIN orders o USING (customer_id);
SELECT c.customer_name,
       o.order_id
FROM   customers c
       RIGHT OUTER JOIN orders o USING (customer_id);
SELECT c.customer_name,
       o.order_id
FROM   customers c
       FULL OUTER JOIN orders o USING (customer_id);
SELECT c.city,
       cat.category_name
FROM   (SELECT DISTINCT city
        FROM   customers) c
       CROSS JOIN categories cat;
SELECT e.employee_name,
       m.employee_name AS manager
FROM   employees e
       LEFT JOIN employees m
       ON e.manager_id = m.employee_id;
SELECT c.customer_name,
       x.order_count
FROM   customers c
       CROSS JOIN LATERAL (SELECT Count(*) AS order_count
                           FROM   orders o
                           WHERE  o.customer_id = c.customer_id) x;
SELECT c.customer_name,
       x.order_id
FROM   customers c
       LEFT JOIN LATERAL (SELECT   order_id
                          FROM     orders o
                          WHERE    o.customer_id = c.customer_id
                          ORDER BY order_date DESC LIMIT 1) x
       ON TRUE;
SELECT c.customer_name,
       o.order_id,
       p.product_name,
       oi.quantity
FROM   customers c
       JOIN orders o USING (customer_id)
       JOIN order_items oi USING (order_id)
       JOIN products p USING (product_id);                                     -- multiple tables
SELECT o.order_id,
       p.product_id
FROM   orders o
       JOIN order_items oi USING (order_id)
       JOIN products p
       ON p.product_id = oi.product_id
          AND p.stock >= 0;
SELECT c.customer_name,
       o.order_id
FROM   customers c
       JOIN orders o USING (customer_id)
WHERE  o.status = 'Delivered';
SELECT   c.customer_name,
         Count(o.order_id) AS n
FROM     customers c
         LEFT JOIN orders o USING (customer_id)
GROUP BY c.customer_id,
         c.customer_name
HAVING   Count(o.order_id) > 1;
SELECT p.product_name,
       s.units
FROM   products p
       JOIN (SELECT   product_id,
                      Sum(quantity) AS units
             FROM     order_items
             GROUP BY product_id) s USING (product_id);
SELECT c.customer_name,
       o.order_id
FROM   customers c
       JOIN orders o USING (customer_id);
SELECT *
FROM   products
       NATURAL JOIN categories;                          -- shared category_id column
SELECT p1.product_name,
       p2.product_name
FROM   products p1
       JOIN products p2
       ON p1.price < p2.price
WHERE  p1.product_id = 1;                                                 -- non-equi join
SELECT c.*
FROM   customers c
WHERE  EXISTS (SELECT 1
               FROM   orders o
               WHERE  o.customer_id = c.customer_id);
SELECT c.*
FROM   customers c
WHERE  NOT EXISTS (SELECT 1
                   FROM   orders o
                   WHERE  o.customer_id = c.customer_id);
SELECT c.*
FROM   customers c
WHERE  c.customer_id IN (SELECT customer_id
                         FROM   orders);

-- One-to-many joins repeat the parent once per matching child; LEFT JOIN keeps unmatched parents with NULL child fields.
-- 8. SUBQUERIES (99-118)
SELECT (SELECT Count(*)
        FROM   orders) AS total_orders;                   -- scalar
SELECT *
FROM   products
WHERE  price = (SELECT Max(price)
                FROM   products); -- single-row result
SELECT *
FROM   products
WHERE  category_id IN (SELECT category_id
                       FROM   categories
                       WHERE  category_name IN ('Books','Home'));
SELECT *
FROM   customers
WHERE  customer_id IN (SELECT customer_id
                       FROM   orders);
SELECT c.customer_name,
       (SELECT Count(*)
        FROM   orders o
        WHERE  o.customer_id = c.customer_id) AS order_count
FROM   customers c;                                                       -- correlated SELECT subquery
SELECT *
FROM   (SELECT   customer_id,
                 Count(*) AS n
        FROM     orders
        GROUP BY customer_id) s
WHERE  n > 1;
SELECT   category_id
FROM     products
GROUP BY category_id
HAVING   Avg(price) > (SELECT Avg(price)
                       FROM   products);
SELECT *
FROM   products
WHERE  product_id IN (SELECT product_id
                      FROM   order_items);

-- Prefer NOT EXISTS over NOT IN when the subquery may contain NULLs.
SELECT *
FROM   products
WHERE  product_id NOT IN (SELECT product_id
                          FROM   order_items
                          WHERE  product_id IS NOT NULL);
SELECT *
FROM   customers c
WHERE  EXISTS (SELECT 1
               FROM   orders o
               WHERE  o.customer_id = c.customer_id);
SELECT *
FROM   customers c
WHERE  NOT EXISTS (SELECT 1
                   FROM   orders o
                   WHERE  o.customer_id = c.customer_id);
SELECT *
FROM   products
WHERE  price > ANY (SELECT price
                    FROM   products
                    WHERE  category_id = 2);
SELECT *
FROM   products
WHERE  price >= ALL (SELECT price
                     FROM   products
                     WHERE  category_id = 4);
SELECT *
FROM   customers c
WHERE  (SELECT Count(*)
        FROM   orders o
        WHERE  o.customer_id = c.customer_id) >= 2;
SELECT *
FROM   products
WHERE  price > (SELECT Avg(price)
                FROM   products); -- non-correlated aggregate
SELECT *
FROM   products
WHERE  category_id IN (SELECT category_id
                       FROM   categories
                       WHERE  category_id IN (SELECT   category_id
                                              FROM     products
                                              GROUP BY category_id
                                              HAVING   Count(*) > 1));
SELECT p.product_name
FROM   products p
WHERE  p.price > (SELECT Avg(p2.price)
                  FROM   products p2
                  WHERE  p2.category_id = p.category_id);
SELECT c.customer_name,
       latest.order_id,
       latest.order_date
FROM   customers c
       CROSS JOIN LATERAL (SELECT   order_id,
                                    order_date
                           FROM     orders o
                           WHERE    o.customer_id = c.customer_id
                           ORDER BY order_date DESC LIMIT 1) latest;

-- UPDATE using subquery (run deliberately; changes prices):
-- UPDATE products SET price = price * 1.05 WHERE category_id = (SELECT category_id FROM categories WHERE category_name = 'Books');
-- DELETE using subquery (run deliberately; removes rows):
-- DELETE FROM orders o WHERE NOT EXISTS (SELECT 1 FROM order_items i WHERE i.order_id = o.order_id);
-- 9. SET OPERATIONS (119-130)
SELECT city
FROM   customers
WHERE  city LIKE 'M%'
UNION
SELECT city
FROM   customers
WHERE  city LIKE 'P%';

SELECT city
FROM   customers
WHERE  city LIKE 'M%'
UNION ALL
SELECT city
FROM   customers
WHERE  city LIKE 'P%';
SELECT customer_id
FROM   customers
INTERSECT
SELECT customer_id
FROM   orders;
SELECT customer_id
FROM   orders
INTERSECT ALL
SELECT customer_id
FROM   orders
WHERE  status = 'Delivered';
SELECT customer_id
FROM   customers
EXCEPT
SELECT customer_id
FROM   orders;
SELECT customer_id
FROM   customers
EXCEPT ALL
SELECT customer_id
FROM   orders;

-- PostgreSQL uses EXCEPT (Oracle MINUS is not PostgreSQL syntax).
(SELECT city
 FROM   customers
 WHERE  city IN ('Mumbai','Pune'))
 UNION
 (SELECT city
  FROM   customers
  WHERE  city IN ('Delhi','Goa'))
 ORDER BY city;
SELECT customer_id
FROM   (SELECT customer_id
        FROM   customers
        EXCEPT
        SELECT customer_id
        FROM   orders) missing;

-- Corresponding set-operation columns must have compatible types and matching column counts.
(SELECT customer_id
 FROM   customers
 UNION
 SELECT customer_id
 FROM   orders)
 INTERSECT
 (SELECT customer_id
  FROM   customers
  EXCEPT
  SELECT customer_id
  FROM   orders);
-- 10. SQL CONSTRAINTS (131-148)
-- These examples use a disposable table so they do not change the practice tables.
-- Run the CREATE TABLE statement first if you want to try the ALTER/INSERT examples.
-- DROP TABLE IF EXISTS constraint_demo;
-- CREATE TABLE constraint_demo (
--     demo_id       INTEGER GENERATED BY DEFAULT AS IDENTITY,
--     code          TEXT NOT NULL,
--     label         TEXT,
--     parent_code   TEXT,
--     quantity      INTEGER DEFAULT 0,
--     CONSTRAINT constraint_demo_pk PRIMARY KEY (demo_id),
--     CONSTRAINT constraint_demo_code_uq UNIQUE (code),
--     CONSTRAINT constraint_demo_quantity_ck CHECK (quantity >= 0),
--     CONSTRAINT constraint_demo_parent_fk FOREIGN KEY (parent_code)
--         REFERENCES constraint_demo (code) ON DELETE SET NULL
-- );
-- 131 PRIMARY KEY: constraint_demo_pk uniquely identifies each row and disallows NULL.
-- 132 FOREIGN KEY: constraint_demo_parent_fk references another row's unique code.
-- 133 UNIQUE: constraint_demo_code_uq prevents duplicate codes.
-- 134 NOT NULL: code is required.
-- 135 CHECK: quantity must be zero or greater.
-- 136 DEFAULT: quantity defaults to zero when omitted.
-- 137 Composite primary key example:
-- CREATE TABLE demo_order_line (
--     order_id INTEGER NOT NULL,
--     line_no  INTEGER NOT NULL,
--     PRIMARY KEY (order_id, line_no)
-- );
-- 138 Composite foreign key example (the referenced pair must be a primary/unique key):
-- CREATE TABLE demo_order_line_detail (
--     order_id INTEGER NOT NULL,
--     line_no  INTEGER NOT NULL,
--     FOREIGN KEY (order_id, line_no)
--         REFERENCES demo_order_line (order_id, line_no)
-- );
-- 139 Named constraints are shown in the constraint_demo definition above.
-- 140 Column-level constraint example:
-- CREATE TABLE demo_column_constraint (id INTEGER PRIMARY KEY, code TEXT NOT NULL UNIQUE);
-- 141 Table-level constraint example:
-- CREATE TABLE demo_table_constraint (a INTEGER, b INTEGER, CONSTRAINT demo_pair_uq UNIQUE (a, b));
-- 142 ON DELETE CASCADE example:
-- FOREIGN KEY (parent_id) REFERENCES demo_parent (id) ON DELETE CASCADE
-- 143 ON DELETE SET NULL example:
-- FOREIGN KEY (parent_id) REFERENCES demo_parent (id) ON DELETE SET NULL
-- 144 RESTRICT / NO ACTION examples:
-- FOREIGN KEY (parent_id) REFERENCES demo_parent (id) ON DELETE RESTRICT
-- FOREIGN KEY (parent_id) REFERENCES demo_parent (id) ON DELETE NO ACTION
-- 145 ON UPDATE CASCADE example:
-- FOREIGN KEY (parent_id) REFERENCES demo_parent (id) ON UPDATE CASCADE
-- 146 DEFERRABLE example:
-- CONSTRAINT demo_parent_fk FOREIGN KEY (parent_id) REFERENCES demo_parent (id)
--     DEFERRABLE INITIALLY DEFERRED
-- 147 Add a constraint and validate it for existing rows:
-- ALTER TABLE constraint_demo ADD CONSTRAINT constraint_demo_label_ck CHECK (label IS NULL OR length(label) > 0) NOT VALID;
-- ALTER TABLE constraint_demo VALIDATE CONSTRAINT constraint_demo_label_ck;
-- 148 Identity columns are shown on demo_id in the constraint_demo definition.

-- 11. ALTER TABLE (149-163)
-- These statements target the disposable constraint_demo table defined above.
-- 149 ADD COLUMN:
-- ALTER TABLE constraint_demo ADD COLUMN created_at TIMESTAMPTZ;
-- 150 DROP COLUMN:
-- ALTER TABLE constraint_demo DROP COLUMN created_at;
-- 151 RENAME COLUMN:
-- ALTER TABLE constraint_demo RENAME COLUMN label TO description;
-- 152 RENAME TABLE:
-- ALTER TABLE constraint_demo RENAME TO constraint_demo_archive;
-- 153 ALTER COLUMN TYPE:
-- ALTER TABLE constraint_demo ALTER COLUMN quantity TYPE BIGINT;
-- 154 USING expression while changing type:
-- ALTER TABLE constraint_demo ALTER COLUMN quantity TYPE TEXT USING quantity::TEXT;
-- 155 SET DEFAULT:
-- ALTER TABLE constraint_demo ALTER COLUMN quantity SET DEFAULT 1;
-- 156 DROP DEFAULT:
-- ALTER TABLE constraint_demo ALTER COLUMN quantity DROP DEFAULT;
-- 157 SET NOT NULL (only after every existing row has a value):
-- ALTER TABLE constraint_demo ALTER COLUMN code SET NOT NULL;
-- 158 DROP NOT NULL:
-- ALTER TABLE constraint_demo ALTER COLUMN label DROP NOT NULL;
-- 159 ADD CONSTRAINT:
-- ALTER TABLE constraint_demo ADD CONSTRAINT constraint_demo_label_ck CHECK (label IS NULL OR length(label) > 0);
-- 160 DROP CONSTRAINT:
-- ALTER TABLE constraint_demo DROP CONSTRAINT constraint_demo_label_ck;
-- 161 RENAME CONSTRAINT:
-- ALTER TABLE constraint_demo RENAME CONSTRAINT constraint_demo_code_uq TO constraint_demo_code_unique;
-- 162 ADD / DROP IDENTITY (use a disposable integer column):
-- ALTER TABLE constraint_demo ADD COLUMN generated_number INTEGER GENERATED BY DEFAULT AS IDENTITY;
-- ALTER TABLE constraint_demo ALTER COLUMN generated_number DROP IDENTITY;
-- 163 Run schema changes transactionally and undo them:
-- BEGIN;
-- ALTER TABLE constraint_demo ADD COLUMN temporary_note TEXT;
-- ROLLBACK;

-- 12. DATA MANIPULATION: INSERT, UPDATE, DELETE (164-184)
-- These examples modify practice data if uncommented. Review the WHERE clause and
-- use BEGIN/ROLLBACK when experimenting. Use actual keys from practice.sql.
-- 164 INSERT INTO:
-- INSERT INTO customers (customer_id, customer_name, email, city, signup_date)
-- VALUES (9001, 'Practice Customer', 'practice9001@example.com', 'Mumbai', DATE '2025-10-01');
-- 165 INSERT multiple rows:
-- INSERT INTO categories (category_id, category_name)
-- VALUES (901, 'Practice Category A'), (902, 'Practice Category B');
-- 166 INSERT SELECT:
-- INSERT INTO customers (customer_id, customer_name, email, city, signup_date)
-- SELECT 9002, 'Practice Copy', 'practice9002@example.com', city, signup_date
-- FROM customers
-- WHERE customer_id = 1;
-- 167 INSERT with DEFAULT values:
-- INSERT INTO constraint_demo (code, label) VALUES ('DEFAULT-1', 'Uses quantity default');
-- 168 UPDATE:
-- UPDATE products SET price = price * 1.05;
-- 169 UPDATE with WHERE:
-- UPDATE products SET price = price * 1.05 WHERE product_id = 1;
-- 170 UPDATE multiple columns:
-- UPDATE products SET price = 899, stock = 50 WHERE product_id = 1;
-- 171 UPDATE with AND / OR / IN / BETWEEN:
-- UPDATE products SET stock = stock + 5
-- WHERE category_id IN (1, 2) AND price BETWEEN 500 AND 5000;
-- 172 UPDATE with CASE:
-- UPDATE orders
-- SET status = CASE WHEN order_date < DATE '2025-10-01' THEN 'Archived' ELSE status END
-- WHERE status = 'Delivered';
-- 173 UPDATE FROM (PostgreSQL syntax):
-- UPDATE products AS p
-- SET price = p.price * 1.05
-- FROM categories AS c
-- WHERE c.category_id = p.category_id AND c.category_name = 'Books';
-- 174 UPDATE with a subquery:
-- UPDATE products
-- SET price = price * 1.05
-- WHERE category_id = (SELECT category_id FROM categories WHERE category_name = 'Books');
-- 175 UPDATE RETURNING:
-- UPDATE products SET stock = stock + 1 WHERE product_id = 1 RETURNING product_id, product_name, stock;
-- 176 DELETE FROM:
-- DELETE FROM order_items WHERE order_item_id = 33;
-- 177 DELETE with WHERE:
-- DELETE FROM orders WHERE order_id = 1010;
-- 178 DELETE with subquery:
-- DELETE FROM orders AS o
-- WHERE NOT EXISTS (SELECT 1 FROM order_items AS oi WHERE oi.order_id = o.order_id);
-- 179 DELETE USING (PostgreSQL syntax):
-- DELETE FROM order_items AS oi
-- USING orders AS o
-- WHERE oi.order_id = o.order_id AND o.status = 'Cancelled';
-- 180 RETURNING works with INSERT, UPDATE, and DELETE; these are additional examples:
-- INSERT INTO categories (category_id, category_name) VALUES (903, 'Returned Category') RETURNING *;
-- DELETE FROM categories WHERE category_id = 903 RETURNING category_id, category_name;
-- 181 INSERT ON CONFLICT DO NOTHING (conflict target must be unique):
-- INSERT INTO categories (category_id, category_name) VALUES (1, 'Electronics') ON CONFLICT (category_id) DO NOTHING;
-- 182 INSERT ON CONFLICT DO UPDATE (upsert):
-- INSERT INTO categories (category_id, category_name) VALUES (1, 'Electronics Updated')
-- ON CONFLICT (category_id) DO UPDATE SET category_name = EXCLUDED.category_name;
-- 183 TRUNCATE removes every row from the selected table; use deliberately:
-- TRUNCATE TABLE constraint_demo RESTART IDENTITY;
-- 184 MERGE is supported in PostgreSQL 15 and later:
-- MERGE INTO categories AS target
-- USING (VALUES (904, 'Merge Practice Category')) AS source (category_id, category_name)
-- ON target.category_id = source.category_id
-- WHEN MATCHED THEN UPDATE SET category_name = source.category_name
-- WHEN NOT MATCHED THEN INSERT (category_id, category_name)
--     VALUES (source.category_id, source.category_name);



