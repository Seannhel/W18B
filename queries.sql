-- W18B Database Assignment

USE store;

-- Insert 5 customers
INSERT INTO store.customer (username, password, created_at)
VALUES
('alex', 'demo123', '2026-01-01 09:00:00'),
('jason', 'demo456', '2026-01-02 10:00:00'),
('michael', 'demo789', '2026-01-03 11:00:00'),
('sarah', 'demo321', '2026-01-04 12:00:00'),
('emily', 'demo654', '2026-01-05 13:00:00');

-- Insert 10 items
INSERT INTO store.item (name, price)
VALUES
('Laptop', 1149.99),
('Monitor', 344.99),
('Keyboard', 103.49),
('Mouse', 57.49),
('Headphones', 172.49),
('USB Cable', 11.49),
('Webcam', 91.99),
('Microphone', 137.99),
('Gaming Chair', 287.49),
('Mouse Pad', 22.99);

-- Insert 20 purchases
INSERT INTO store.purchase (customer_id, item_id, purchase_time)
VALUES
(1, 1, '2026-02-01 10:00:00'),
(1, 3, '2026-02-01 10:00:00'),
(1, 4, '2026-03-05 11:30:00'),
(1, 10, '2026-04-10 14:00:00'),
(2, 2, '2026-02-03 09:00:00'),
(2, 5, '2026-02-03 09:00:00'),
(2, 6, '2026-03-12 12:00:00'),
(2, 8, '2026-05-15 15:00:00'),
(3, 9, '2026-02-05 13:00:00'),
(3, 3, '2026-02-05 13:00:00'),
(3, 7, '2026-04-18 16:00:00'),
(3, 4, '2026-06-20 10:00:00'),
(4, 1, '2026-03-01 11:00:00'),
(4, 2, '2026-03-01 11:00:00'),
(4, 5, '2026-05-10 14:00:00'),
(4, 6, '2026-07-15 09:00:00'),
(5, 7, '2026-03-08 12:00:00'),
(5, 8, '2026-03-08 12:00:00'),
(5, 9, '2026-08-10 15:00:00'),
(5, 10, '2026-09-20 16:00:00');

-- Five most recent purchases
SELECT c.username, i.name AS item_name, p.purchase_time
FROM store.purchase p
JOIN store.customer c ON p.customer_id = c.id
JOIN store.item i ON p.item_id = i.id
ORDER BY p.purchase_time DESC, p.id DESC
LIMIT 5;

-- Stored procedure: Five most recent purchases
CREATE PROCEDURE store.five_recent_purchases()
SELECT c.username, i.name AS item_name, p.purchase_time
FROM store.purchase p
JOIN store.customer c ON p.customer_id = c.id
JOIN store.item i ON p.item_id = i.id
ORDER BY p.purchase_time DESC, p.id DESC
LIMIT 5;

CALL store.five_recent_purchases();

-- Count purchases made by each customer
SELECT c.username, COUNT(p.id) AS purchase_count
FROM store.customer c
LEFT JOIN store.purchase p ON c.id = p.customer_id
GROUP BY c.id, c.username;

-- Stored procedure: Customer purchases
CREATE PROCEDURE store.customer_purchases(IN p_customer_id INT)
SELECT c.username, COUNT(p.id) AS purchase_count
FROM store.customer c
LEFT JOIN store.purchase p ON c.id = p.customer_id
WHERE c.id = p_customer_id
GROUP BY c.id, c.username;

CALL store.customer_purchases(1);
CALL store.customer_purchases(3);
CALL store.customer_purchases(5);

-- BONUS 1: Total customer spending
SELECT c.username, SUM(i.price) AS total_spent
FROM store.customer c
JOIN store.purchase p ON c.id = p.customer_id
JOIN store.item i ON p.item_id = i.id
GROUP BY c.id, c.username;

-- BONUS 1: Stored procedure
CREATE PROCEDURE store.customer_total_spent(IN p_date DATE)
SELECT c.username, SUM(i.price) AS total_spent
FROM store.customer c
JOIN store.purchase p ON c.id = p.customer_id
JOIN store.item i ON p.item_id = i.id
WHERE DATE(p.purchase_time) > p_date
GROUP BY c.id, c.username;

CALL store.customer_total_spent('2026-01-01');
CALL store.customer_total_spent('2026-04-01');
CALL store.customer_total_spent('2026-06-01');

-- BONUS 2: Average customer spending per purchased item
SELECT c.username, ROUND(AVG(i.price), 2) AS average_spent
FROM store.customer c
JOIN store.purchase p ON c.id = p.customer_id
JOIN store.item i ON p.item_id = i.id
GROUP BY c.id, c.username;

-- BONUS 2: Stored procedure
CREATE PROCEDURE store.customer_average_spent(
    IN p_date DATE,
    IN p_customer_id INT
)
SELECT c.username, ROUND(AVG(i.price), 2) AS average_spent
FROM store.customer c
JOIN store.purchase p ON c.id = p.customer_id
JOIN store.item i ON p.item_id = i.id
WHERE DATE(p.purchase_time) > p_date
AND c.id = p_customer_id
GROUP BY c.id, c.username;

CALL store.customer_average_spent('2026-01-01', 1);
CALL store.customer_average_spent('2026-04-01', 3);
CALL store.customer_average_spent('2026-06-01', 5);