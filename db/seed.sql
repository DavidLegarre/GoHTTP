-- Populates mockdb with randomly generated data on every run.
USE mockdb;
GO

SET NOCOUNT ON;

DECLARE @user_count    INT = 50;
DECLARE @product_count INT = 40;
DECLARE @order_count   INT = 200;

DECLARE @first_names TABLE (name NVARCHAR(50));
INSERT INTO @first_names (name) VALUES
    (N'Alice'), (N'Bob'), (N'Carla'), (N'David'), (N'Emma'),
    (N'Farid'), (N'Grace'), (N'Hugo'), (N'Ivy'), (N'Jonas');

DECLARE @last_names TABLE (name NVARCHAR(50));
INSERT INTO @last_names (name) VALUES
    (N'Smith'), (N'Garcia'), (N'Chen'), (N'Patel'), (N'Kim'),
    (N'Muller'), (N'Silva'), (N'Dubois'), (N'Tanaka'), (N'Brown');

DECLARE @countries TABLE (name NVARCHAR(60));
INSERT INTO @countries (name) VALUES
    (N'USA'), (N'Canada'), (N'Mexico'), (N'Germany'), (N'France'),
    (N'Japan'), (N'Brazil'), (N'India'), (N'UK'), (N'Australia');

DECLARE @adjectives TABLE (name NVARCHAR(50));
INSERT INTO @adjectives (name) VALUES
    (N'Wireless'), (N'Classic'), (N'Compact'), (N'Premium'),
    (N'Vintage'), (N'Eco'), (N'Smart'), (N'Portable');

DECLARE @nouns TABLE (name NVARCHAR(50));
INSERT INTO @nouns (name) VALUES
    (N'Headphones'), (N'Jacket'), (N'Novel'), (N'Lamp'), (N'Bottle'), (N'Keyboard'),
    (N'Backpack'), (N'Sneakers'), (N'Candle'), (N'Mug'), (N'Monitor'), (N'Desk'),
    (N'Chair'), (N'Camera'), (N'Speaker'), (N'Watch');

DECLARE @categories TABLE (name NVARCHAR(60));
INSERT INTO @categories (name) VALUES
    (N'Electronics'), (N'Clothing'), (N'Books'), (N'Home'),
    (N'Sports'), (N'Toys'), (N'Beauty'), (N'Garden');

-- weighted: paid/shipped/delivered are more likely
DECLARE @statuses TABLE (name NVARCHAR(20));
INSERT INTO @statuses (name) VALUES
    (N'pending'), (N'paid'), (N'paid'), (N'shipped'), (N'shipped'),
    (N'delivered'), (N'delivered'), (N'delivered'), (N'cancelled'), (N'refunded');

DECLARE @i INT, @order_id INT, @line_count INT, @line INT, @product_id INT, @quantity INT;
DECLARE @first_name NVARCHAR(50), @last_name NVARCHAR(50), @country NVARCHAR(60);
DECLARE @adjective NVARCHAR(50), @noun NVARCHAR(50), @category NVARCHAR(60), @status NVARCHAR(20);

-- users
SET @i = 1;
WHILE @i <= @user_count
BEGIN
    SELECT TOP (1) @first_name = name FROM @first_names ORDER BY NEWID();
    SELECT TOP (1) @last_name  = name FROM @last_names  ORDER BY NEWID();
    SELECT TOP (1) @country    = name FROM @countries   ORDER BY NEWID();

    INSERT INTO users (full_name, email, country, created_at)
    VALUES (
        @first_name + N' ' + @last_name,
        CONCAT(N'user', @i, N'@mock.local'),
        @country,
        DATEADD(DAY, -ABS(CHECKSUM(NEWID()) % 540), SYSUTCDATETIME())
    );
    SET @i = @i + 1;
END;

-- products
SET @i = 1;
WHILE @i <= @product_count
BEGIN
    SELECT TOP (1) @adjective = name FROM @adjectives ORDER BY NEWID();
    SELECT TOP (1) @noun      = name FROM @nouns      ORDER BY NEWID();
    SELECT TOP (1) @category  = name FROM @categories ORDER BY NEWID();

    INSERT INTO products (name, category, price, stock, created_at)
    VALUES (
        @adjective + N' ' + @noun,
        @category,
        CAST(5.00 + ABS(CHECKSUM(NEWID()) % 20000) / 100.0 AS DECIMAL(10,2)),
        ABS(CHECKSUM(NEWID()) % 500),
        DATEADD(DAY, -ABS(CHECKSUM(NEWID()) % 540), SYSUTCDATETIME())
    );
    SET @i = @i + 1;
END;

-- orders
SET @i = 1;
WHILE @i <= @order_count
BEGIN
    SELECT TOP (1) @status = name FROM @statuses ORDER BY NEWID();

    INSERT INTO orders (user_id, status, created_at)
    VALUES (
        1 + ABS(CHECKSUM(NEWID()) % @user_count),
        @status,
        DATEADD(DAY, -ABS(CHECKSUM(NEWID()) % 365), SYSUTCDATETIME())
    );
    SET @i = @i + 1;
END;

-- order_items: 1..4 random lines per order, price snapshotted from the product
SET @order_id = 1;
WHILE @order_id <= @order_count
BEGIN
    SET @line_count = 1 + ABS(CHECKSUM(NEWID()) % 4);
    SET @line = 0;
    WHILE @line < @line_count
    BEGIN
        SET @product_id = 1 + ABS(CHECKSUM(NEWID()) % @product_count);
        SET @quantity   = 1 + ABS(CHECKSUM(NEWID()) % 5);

        INSERT INTO order_items (order_id, product_id, quantity, unit_price)
        SELECT @order_id, p.id, @quantity, p.price
        FROM products p
        WHERE p.id = @product_id;

        SET @line = @line + 1;
    END;
    SET @order_id = @order_id + 1;
END;

-- derive order totals from line items
UPDATE o
SET o.total = t.items_total
FROM orders o
JOIN (
    SELECT order_id, SUM(quantity * unit_price) AS items_total
    FROM order_items
    GROUP BY order_id
) t ON t.order_id = o.id;
GO
