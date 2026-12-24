-- Populates mockdb with randomly generated data on every run.
INSERT INTO users (full_name, email, country, created_at)
SELECT
    (ARRAY['Alice','Bob','Carla','David','Emma','Farid','Grace','Hugo','Ivy','Jonas'])[1 + floor(random() * 10)::int] || ' ' ||
    (ARRAY['Smith','Garcia','Chen','Patel','Kim','Muller','Silva','Dubois','Tanaka','Brown'])[1 + floor(random() * 10)::int],
    'user' || i || '@mock.local',
    (ARRAY['USA','Canada','Mexico','Germany','France','Japan','Brazil','India','UK','Australia'])[1 + floor(random() * 10)::int],
    now() - random() * interval '540 days'
FROM generate_series(1, 50) AS i;

INSERT INTO products (name, category, price, stock, created_at)
SELECT
    (ARRAY['Wireless','Classic','Compact','Premium','Vintage','Eco','Smart','Portable'])[1 + floor(random() * 8)::int] || ' ' ||
    (ARRAY['Headphones','Jacket','Novel','Lamp','Bottle','Keyboard','Backpack','Sneakers','Candle','Mug','Monitor','Desk','Chair','Camera','Speaker','Watch'])[1 + floor(random() * 16)::int],
    (ARRAY['Electronics','Clothing','Books','Home','Sports','Toys','Beauty','Garden'])[1 + floor(random() * 8)::int],
    (5.00 + random() * 200)::numeric(10,2),
    floor(random() * 500)::int,
    now() - random() * interval '540 days'
FROM generate_series(1, 40);

INSERT INTO orders (user_id, status, created_at)
SELECT
    1 + floor(random() * 50)::int,
    (ARRAY['pending','paid','paid','shipped','shipped','delivered','delivered','delivered','cancelled','refunded'])[1 + floor(random() * 10)::int],
    now() - random() * interval '365 days'
FROM generate_series(1, 200);

WITH line_counts AS (
    SELECT id AS order_id, 1 + floor(random() * 4)::int AS line_count
    FROM orders
),
lines AS (
    SELECT lc.order_id,
           1 + floor(random() * 40)::int AS product_id,
           1 + floor(random() * 5)::int AS quantity
    FROM line_counts lc
    CROSS JOIN LATERAL generate_series(1, lc.line_count) AS g(n)
)
INSERT INTO order_items (order_id, product_id, quantity, unit_price)
SELECT l.order_id, p.id, l.quantity, p.price
FROM lines l
JOIN products p ON p.id = l.product_id;

UPDATE orders o
SET total = t.items_total
FROM (
    SELECT order_id, SUM(quantity * unit_price) AS items_total
    FROM order_items
    GROUP BY order_id
) t
WHERE t.order_id = o.id;
