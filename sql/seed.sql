-- =============================================
-- NLP-SQL Demo Database Schema & Seed Data
-- Simulates a small e-commerce / payments system
-- =============================================

-- Customers
CREATE TABLE IF NOT EXISTS customers (
    customer_id   SERIAL PRIMARY KEY,
    first_name    VARCHAR(50) NOT NULL,
    last_name     VARCHAR(50) NOT NULL,
    email         VARCHAR(100) UNIQUE NOT NULL,
    phone         VARCHAR(20),
    city          VARCHAR(50),
    country       VARCHAR(50) DEFAULT 'USA',
    created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Products
CREATE TABLE IF NOT EXISTS products (
    product_id    SERIAL PRIMARY KEY,
    name          VARCHAR(100) NOT NULL,
    category      VARCHAR(50),
    price         NUMERIC(10,2) NOT NULL,
    stock_qty     INTEGER DEFAULT 0,
    created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Orders
CREATE TABLE IF NOT EXISTS orders (
    order_id      SERIAL PRIMARY KEY,
    customer_id   INTEGER REFERENCES customers(customer_id),
    order_date    DATE NOT NULL DEFAULT CURRENT_DATE,
    status        VARCHAR(20) DEFAULT 'pending',
    total_amount  NUMERIC(10,2),
    shipping_city VARCHAR(50),
    created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Order Items
CREATE TABLE IF NOT EXISTS order_items (
    item_id       SERIAL PRIMARY KEY,
    order_id      INTEGER REFERENCES orders(order_id),
    product_id    INTEGER REFERENCES products(product_id),
    quantity      INTEGER NOT NULL DEFAULT 1,
    unit_price    NUMERIC(10,2) NOT NULL
);

-- Payments
CREATE TABLE IF NOT EXISTS payments (
    payment_id      SERIAL PRIMARY KEY,
    order_id        INTEGER REFERENCES orders(order_id),
    customer_id     INTEGER REFERENCES customers(customer_id),
    amount          NUMERIC(10,2) NOT NULL,
    payment_method  VARCHAR(30) NOT NULL,
    payment_status  VARCHAR(20) DEFAULT 'completed',
    payment_date    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    transaction_ref VARCHAR(50)
);

-- =============================================
-- Seed Data
-- =============================================

INSERT INTO customers (first_name, last_name, email, phone, city, country) VALUES
('Alice',   'Johnson',  'alice.johnson@email.com',   '555-0101', 'New York',      'USA'),
('Bob',     'Smith',    'bob.smith@email.com',       '555-0102', 'Los Angeles',   'USA'),
('Charlie', 'Brown',    'charlie.brown@email.com',   '555-0103', 'Chicago',       'USA'),
('Diana',   'Prince',   'diana.prince@email.com',    '555-0104', 'Seattle',       'USA'),
('Eve',     'Davis',    'eve.davis@email.com',        '555-0105', 'Austin',        'USA'),
('Frank',   'Miller',   'frank.miller@email.com',    '555-0106', 'Denver',        'USA'),
('Grace',   'Lee',      'grace.lee@email.com',       '555-0107', 'San Francisco', 'USA'),
('Hank',    'Wilson',   'hank.wilson@email.com',     '555-0108', 'Boston',        'USA'),
('Ivy',     'Chen',     'ivy.chen@email.com',        '555-0109', 'Portland',      'USA'),
('Jack',    'Taylor',   'jack.taylor@email.com',     '555-0110', 'Miami',         'USA');

INSERT INTO products (name, category, price, stock_qty) VALUES
('Wireless Mouse',       'Electronics',  29.99,  150),
('Mechanical Keyboard',  'Electronics',  89.99,  75),
('USB-C Hub',            'Electronics',  45.00,  200),
('Standing Desk',        'Furniture',    349.99, 30),
('Ergonomic Chair',      'Furniture',    499.99, 20),
('Monitor 27"',          'Electronics',  299.99, 50),
('Webcam HD',            'Electronics',  69.99,  100),
('Desk Lamp',            'Furniture',    39.99,  120),
('Noise Cancelling Headphones', 'Electronics', 199.99, 60),
('Laptop Stand',         'Accessories',  24.99,  180);

INSERT INTO orders (customer_id, order_date, status, total_amount, shipping_city) VALUES
(1,  '2025-01-15', 'delivered',  119.98, 'New York'),
(2,  '2025-01-20', 'delivered',  349.99, 'Los Angeles'),
(3,  '2025-02-01', 'delivered',  89.99,  'Chicago'),
(1,  '2025-02-14', 'delivered',  499.99, 'New York'),
(4,  '2025-02-28', 'shipped',   299.99, 'Seattle'),
(5,  '2025-03-05', 'delivered',  74.98,  'Austin'),
(6,  '2025-03-10', 'delivered',  199.99, 'Denver'),
(7,  '2025-03-15', 'pending',   539.98, 'San Francisco'),
(2,  '2025-03-20', 'delivered',  45.00,  'Los Angeles'),
(8,  '2025-04-01', 'shipped',   159.98, 'Boston'),
(9,  '2025-04-05', 'pending',   89.99,  'Portland'),
(10, '2025-04-10', 'delivered',  269.98, 'Miami'),
(3,  '2025-04-15', 'delivered',  349.99, 'Chicago'),
(5,  '2025-04-20', 'shipped',   29.99,  'Austin'),
(1,  '2025-05-01', 'pending',   399.98, 'New York');

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
(1,  1,  2,  29.99),
(1,  3,  1,  45.00),
(2,  4,  1,  349.99),
(3,  2,  1,  89.99),
(4,  5,  1,  499.99),
(5,  6,  1,  299.99),
(6,  1,  1,  29.99),
(6,  3,  1,  45.00),
(7,  9,  1,  199.99),
(8,  4,  1,  349.99),
(8,  9,  1,  199.99),
(9,  3,  1,  45.00),
(10, 7,  1,  69.99),
(10, 2,  1,  89.99),
(11, 2,  1,  89.99),
(12, 9,  1,  199.99),
(12, 7,  1,  69.99),
(13, 4,  1,  349.99),
(14, 1,  1,  29.99),
(15, 6,  1,  299.99),
(15, 2,  1,  89.99);

INSERT INTO payments (order_id, customer_id, amount, payment_method, payment_status, payment_date, transaction_ref) VALUES
(1,  1,  119.98, 'credit_card',  'completed', '2025-01-15 10:30:00', 'TXN-20250115-001'),
(2,  2,  349.99, 'debit_card',   'completed', '2025-01-20 14:15:00', 'TXN-20250120-002'),
(3,  3,  89.99,  'paypal',       'completed', '2025-02-01 09:00:00', 'TXN-20250201-003'),
(4,  1,  499.99, 'credit_card',  'completed', '2025-02-14 16:45:00', 'TXN-20250214-004'),
(5,  4,  299.99, 'credit_card',  'completed', '2025-02-28 11:20:00', 'TXN-20250228-005'),
(6,  5,  74.98,  'paypal',       'completed', '2025-03-05 13:10:00', 'TXN-20250305-006'),
(7,  6,  199.99, 'debit_card',   'completed', '2025-03-10 08:30:00', 'TXN-20250310-007'),
(8,  7,  539.98, 'credit_card',  'pending',   '2025-03-15 15:00:00', 'TXN-20250315-008'),
(9,  2,  45.00,  'paypal',       'completed', '2025-03-20 10:45:00', 'TXN-20250320-009'),
(10, 8,  159.98, 'credit_card',  'completed', '2025-04-01 12:00:00', 'TXN-20250401-010'),
(11, 9,  89.99,  'debit_card',   'pending',   '2025-04-05 09:30:00', 'TXN-20250405-011'),
(12, 10, 269.98, 'credit_card',  'completed', '2025-04-10 14:20:00', 'TXN-20250410-012'),
(13, 3,  349.99, 'paypal',       'completed', '2025-04-15 16:00:00', 'TXN-20250415-013'),
(14, 5,  29.99,  'debit_card',   'completed', '2025-04-20 11:15:00', 'TXN-20250420-014'),
(15, 1,  399.98, 'credit_card',  'pending',   '2025-05-01 10:00:00', 'TXN-20250501-015');
