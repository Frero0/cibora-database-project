PRAGMA foreign_keys = ON;

-- Valid update: the rider changes to the paused state.
UPDATE riders SET status = 'paused' WHERE id = 'R-001';

-- Valid cancellation: order 4 has not been assigned yet.
UPDATE orders SET status = 'cancelled' WHERE id = 4;

-- Deleting a user also deletes the related wallet and payment methods.
-- A temporary record keeps the demonstration repeatable and leaves the main
-- sample data unchanged.
INSERT INTO users (email, full_name, phone, password_hash, delivery_address)
VALUES ('temp@example.com', 'Temporary User', '3339998877', 'demo', 'Test Street 1');
INSERT INTO wallets VALUES ('temp@example.com', 'IT-CIB-TEMP', 1000);
DELETE FROM users WHERE email = 'temp@example.com';

SELECT id, status FROM riders WHERE id = 'R-001';
SELECT id AS order_id, status FROM orders WHERE id = 4;
SELECT COUNT(*) AS orphan_wallets
FROM wallets AS w LEFT JOIN users AS u ON u.email = w.user_email
WHERE u.email IS NULL;
