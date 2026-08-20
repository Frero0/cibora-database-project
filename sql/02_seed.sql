PRAGMA foreign_keys = ON;
BEGIN;

INSERT INTO users (email, full_name, phone, password_hash, delivery_address) VALUES
('mario.rossi@example.com', 'Mario Rossi', '3331112233', 'demo$not-a-real-hash', 'Via Roma 123, Milano'),
('giulia.verdi@example.com', 'Giulia Verdi', '3332223344', 'demo$not-a-real-hash', 'Via Milano 456, Roma'),
('luca.bianchi@example.com', 'Luca Bianchi', '3333334455', 'demo$not-a-real-hash', 'Via Napoli 789, Torino');

INSERT INTO wallets VALUES
('mario.rossi@example.com', 'IT-CIB-0001', 8500),
('giulia.verdi@example.com', 'IT-CIB-0002', 4200),
('luca.bianchi@example.com', 'IT-CIB-0003', 6100);

INSERT INTO payment_methods (id, user_email, kind, label) VALUES
(1, 'mario.rossi@example.com', 'card', 'Mastercard • 4242'),
(2, 'giulia.verdi@example.com', 'paypal', 'PayPal personale'),
(3, 'luca.bianchi@example.com', 'satispay', 'Satispay');

INSERT INTO premium_subscriptions VALUES
('mario.rossi@example.com', '2024-01-01', '2025-01-01', 'Piano annuale', 'Priorità e consegne gratuite');

INSERT INTO discount_codes VALUES
('BENVENUTO10', 'mario.rossi@example.com', '2026-12-31', 10, '2024-04-25 10:00:00'),
('PAUSA15', 'giulia.verdi@example.com', '2026-12-31', 15, NULL);

INSERT INTO restaurants VALUES
(1, 'Pizza al Taglio', 'pizza@example.com', 'Via Roma 123, Milano', 'Pizza romana, teglie e supplì.', 250, 'pizza.jpg', '11:00', '23:00'),
(2, 'Trattoria da Giovanni', 'giovanni@example.com', 'Via Garibaldi 456, Roma', 'Cucina romana senza scorciatoie.', 300, 'trattoria.jpg', '12:00', '23:30'),
(3, 'Sushi Bar', 'sushi@example.com', 'Corso Vittorio Emanuele 789, Torino', 'Nigiri e sashimi preparati al momento.', 350, 'sushi.jpg', '11:30', '22:30');

INSERT INTO food_categories VALUES ('Pizza'), ('Italiano'), ('Sushi');
INSERT INTO restaurant_categories VALUES (1, 'Pizza'), (1, 'Italiano'), (2, 'Italiano'), (3, 'Sushi');
INSERT INTO top_partner_periods VALUES (2, '2024-02-01', NULL);

INSERT INTO dish_lists VALUES
(1, 1, 'Promozioni', 'Le offerte che cambiano ogni settimana'),
(2, 1, 'Pizza', 'Le nostre teglie'),
(3, 2, 'Primi', 'Pasta fresca e classici romani'),
(4, 3, 'Sushi', 'Selezione dello chef');

INSERT INTO dishes VALUES
(1, 1, 'Margherita', 'margherita.jpg', 'Pomodoro, mozzarella, basilico', 'Glutine, latte', 650, 0),
(2, 1, 'Diavola', 'diavola.jpg', 'Pomodoro, mozzarella, salame piccante', 'Glutine, latte', 800, 10),
(3, 2, 'Tagliatelle al ragù', 'tagliatelle.jpg', 'Pasta fresca, ragù', 'Glutine, uova', 1100, 0),
(4, 3, 'Sashimi misto', 'sashimi.jpg', 'Salmone, tonno, ricciola', 'Pesce', 1500, 0);

INSERT INTO list_dishes VALUES (1, 2), (2, 1), (2, 2), (3, 3), (4, 4);

INSERT INTO vehicles VALUES
('BIKE-001', 'bicycle', 'Bicicletta urbana', NULL),
('EBIKE-001', 'electric_bicycle', 'Bicicletta elettrica', 70),
('SCOOT-001', 'scooter', 'Monopattino elettrico', 35);

INSERT INTO riders VALUES
('R-001', 'marco.rider@example.com', 'Via Dante, Milano', 'available', 'EBIKE-001'),
('R-002', 'anna.rider@example.com', 'Piazza Navona, Roma', 'busy', 'BIKE-001'),
('R-003', 'paolo.rider@example.com', 'Via Po, Torino', 'available', 'EBIKE-001');

INSERT INTO orders VALUES
(1, 'mario.rossi@example.com', 1, 'BENVENUTO10', '2024-04-25 12:00:00', 'delivered', 1420),
(2, 'giulia.verdi@example.com', 2, NULL, '2024-04-26 13:30:00', 'delivered', 1400),
(3, 'luca.bianchi@example.com', 3, NULL, '2024-04-27 20:45:00', 'delivered', 1850),
(4, 'mario.rossi@example.com', 1, NULL, '2024-04-28 19:15:00', 'created', 900);

INSERT INTO order_items VALUES
(1, 1, 2, 650),
(2, 3, 1, 1100),
(3, 4, 1, 1500),
(4, 1, 1, 650);

INSERT INTO deliveries VALUES
(1, 'R-001', '2024-04-25 12:10:00', '2024-04-25 12:42:00', 200),
(2, 'R-002', '2024-04-26 13:40:00', '2024-04-26 14:15:00', 0),
(3, 'R-001', '2024-04-27 20:55:00', '2024-04-27 21:20:00', 150);

INSERT INTO restaurant_reviews VALUES
(1, 5, 'Pizza ancora calda: promossa.', '2024-04-25 13:00:00'),
(2, 4, 'Consegna puntuale e pasta ottima.', '2024-04-26 15:00:00'),
(3, 3, 'Buono, ma un po’ in ritardo.', '2024-04-27 22:00:00');

INSERT INTO rider_reviews VALUES
(1, 5, 'Gentile e velocissimo.', '2024-04-25 13:01:00'),
(2, 4, NULL, '2024-04-26 15:01:00'),
(3, 4, 'Consegna curata.', '2024-04-27 22:01:00');

INSERT INTO messages VALUES
(1, 1, '2024-04-25 12:20:00', 'user', 'rider', 'Citofono Rossi, secondo piano.'),
(2, 1, '2024-04-25 12:21:00', 'rider', 'user', 'Perfetto, arrivo tra dieci minuti.');

INSERT INTO support_tickets VALUES
(1, 'giulia.verdi@example.com', 2, 'report', 'Mancava una bevanda.', 'closed', '2024-04-26 15:10:00', '2024-04-26 16:00:00');

INSERT INTO leaderboard_entries VALUES
('2024-04', 'fastest_riders', 1, 'R-001', 28.5),
('2024-04', 'popular_foods', 1, 'Margherita', 1200),
('2024-04', 'top_restaurants', 1, 'Pizza al Taglio', 5),
('2024-04', 'top_spenders', 1, 'mario.rossi@example.com', 2320);

COMMIT;
