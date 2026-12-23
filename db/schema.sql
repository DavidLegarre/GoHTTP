-- Mock SQL Server schema. Re-runnable: drops and recreates the tables in mockdb.
IF DB_ID(N'mockdb') IS NULL
    CREATE DATABASE mockdb;
GO

USE mockdb;
GO

DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS users;
GO

CREATE TABLE users (
    id         INT IDENTITY(1,1) PRIMARY KEY,
    full_name  NVARCHAR(100) NOT NULL,
    email      NVARCHAR(255) NOT NULL UNIQUE,
    country    NVARCHAR(60)  NOT NULL,
    created_at DATETIME2(0)  NOT NULL DEFAULT SYSUTCDATETIME()
);

CREATE TABLE products (
    id         INT IDENTITY(1,1) PRIMARY KEY,
    name       NVARCHAR(120)  NOT NULL,
    category   NVARCHAR(60)   NOT NULL,
    price      DECIMAL(10,2)  NOT NULL CHECK (price >= 0),
    stock      INT            NOT NULL CHECK (stock >= 0),
    created_at DATETIME2(0)   NOT NULL DEFAULT SYSUTCDATETIME()
);

CREATE TABLE orders (
    id         INT IDENTITY(1,1) PRIMARY KEY,
    user_id    INT            NOT NULL REFERENCES users(id),
    status     NVARCHAR(20)   NOT NULL
               CHECK (status IN (N'pending', N'paid', N'shipped', N'delivered', N'cancelled', N'refunded')),
    total      DECIMAL(10,2)  NOT NULL DEFAULT 0,
    created_at DATETIME2(0)   NOT NULL DEFAULT SYSUTCDATETIME()
);

CREATE TABLE order_items (
    id         INT IDENTITY(1,1) PRIMARY KEY,
    order_id   INT            NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    product_id INT            NOT NULL REFERENCES products(id),
    quantity   INT            NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(10,2)  NOT NULL CHECK (unit_price >= 0)
);

CREATE INDEX ix_orders_user_id ON orders(user_id);
CREATE INDEX ix_orders_created_at ON orders(created_at);
CREATE INDEX ix_order_items_order_id ON order_items(order_id);
CREATE INDEX ix_order_items_product_id ON order_items(product_id);
CREATE INDEX ix_products_category ON products(category);
