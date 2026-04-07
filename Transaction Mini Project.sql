-- DBMS Project 
CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    user_id INT,
    amount DECIMAL(10,2),
    status VARCHAR(20) DEFAULT 'Placed',
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE wallets (
    user_id INT PRIMARY KEY,
    balance DECIMAL(10,2) DEFAULT 0
);
CREATE TABLE transactions (
    txn_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    amount DECIMAL(10,2),
    status VARCHAR(20),
    txn_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
-- Insert user wallet
INSERT INTO wallets (user_id, balance) VALUES (1, 1000);

-- Insert order
INSERT INTO orders (order_id, user_id, amount, status)
VALUES (101, 1, 500, 'Placed'),
(102, 2, 3000, 'Placed'),
(103, 3, 5000, 'Placed'),
(104, 4, 1500, 'Placed'),
(105, 5, 5500, 'Placed');

START TRANSACTION;

-- Lock order row
SELECT * FROM orders WHERE order_id = 101 FOR UPDATE;

-- Refund to wallet
UPDATE wallets
SET balance = balance + (SELECT amount FROM orders WHERE order_id = 101)
WHERE user_id = (SELECT user_id FROM orders WHERE order_id = 101);

-- Check if refund failed
-- (MySQL condition simulation)
-- If no rows updated → rollback

-- Cancel order only after refund success
UPDATE orders
SET status = 'Cancelled'
WHERE order_id = 101;

-- Record transaction
INSERT INTO transactions (user_id, amount, status)
VALUES (
    (SELECT user_id FROM orders WHERE order_id = 101),
    (SELECT amount FROM orders WHERE order_id = 101),
    'Refunded'
);

COMMIT;
SELECT * FROM wallets;
SELECT * FROM transactions;