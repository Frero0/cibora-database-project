PRAGMA foreign_keys = ON;

-- Una modifica valida: il rider si mette in pausa.
UPDATE riders SET status = 'paused' WHERE id = 'R-001';

-- Una cancellazione valida: l'ordine 4 non è ancora assegnato.
UPDATE orders SET status = 'cancelled' WHERE id = 4;

-- Eliminando un utente, wallet e metodi di pagamento vengono rimossi in cascata.
-- Usiamo un record temporaneo per rendere la dimostrazione ripetibile e non
-- distruggere i dati principali del seed.
INSERT INTO users (email, full_name, phone, password_hash, delivery_address)
VALUES ('temp@example.com', 'Utente Temporaneo', '3339998877', 'demo', 'Via Test 1');
INSERT INTO wallets VALUES ('temp@example.com', 'IT-CIB-TEMP', 1000);
DELETE FROM users WHERE email = 'temp@example.com';

SELECT id, status FROM riders WHERE id = 'R-001';
SELECT id AS order_id, status FROM orders WHERE id = 4;
SELECT COUNT(*) AS orphan_wallets
FROM wallets AS w LEFT JOIN users AS u ON u.email = w.user_email
WHERE u.email IS NULL;
