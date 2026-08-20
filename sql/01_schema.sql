PRAGMA foreign_keys = ON;

BEGIN;

CREATE TABLE users (
    email TEXT PRIMARY KEY,
    full_name TEXT NOT NULL,
    phone TEXT NOT NULL UNIQUE
        CHECK (length(phone) = 10 AND phone NOT GLOB '*[^0-9]*'),
    password_hash TEXT NOT NULL,
    delivery_address TEXT NOT NULL,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE wallets (
    user_email TEXT PRIMARY KEY REFERENCES users(email) ON DELETE CASCADE,
    account_number TEXT NOT NULL UNIQUE,
    balance_cents INTEGER NOT NULL DEFAULT 0 CHECK (balance_cents >= 0)
);

CREATE TABLE payment_methods (
    id INTEGER PRIMARY KEY,
    user_email TEXT NOT NULL REFERENCES users(email) ON DELETE CASCADE,
    kind TEXT NOT NULL CHECK (kind IN ('card', 'paypal', 'satispay', 'apple_pay', 'cash')),
    label TEXT NOT NULL,
    UNIQUE (user_email, kind, label)
);

CREATE TABLE premium_subscriptions (
    user_email TEXT PRIMARY KEY REFERENCES users(email) ON DELETE CASCADE,
    starts_on TEXT NOT NULL,
    ends_on TEXT NOT NULL,
    details TEXT NOT NULL,
    benefits TEXT NOT NULL,
    CHECK (date(ends_on) > date(starts_on))
);

CREATE TABLE discount_codes (
    code TEXT PRIMARY KEY,
    user_email TEXT NOT NULL REFERENCES users(email) ON DELETE CASCADE,
    valid_until TEXT NOT NULL,
    percentage INTEGER NOT NULL CHECK (percentage BETWEEN 1 AND 100),
    used_at TEXT
);

CREATE TABLE restaurants (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    email TEXT NOT NULL UNIQUE,
    address TEXT NOT NULL,
    description TEXT NOT NULL,
    shipping_cost_cents INTEGER NOT NULL CHECK (shipping_cost_cents >= 0),
    image_url TEXT,
    opens_at TEXT NOT NULL,
    closes_at TEXT NOT NULL,
    CHECK (time(opens_at) < time(closes_at)),
    UNIQUE (name, address)
);

CREATE TABLE food_categories (
    name TEXT PRIMARY KEY
);

CREATE TABLE restaurant_categories (
    restaurant_id INTEGER NOT NULL REFERENCES restaurants(id) ON DELETE CASCADE,
    category_name TEXT NOT NULL REFERENCES food_categories(name) ON DELETE CASCADE,
    PRIMARY KEY (restaurant_id, category_name)
);

CREATE TABLE top_partner_periods (
    restaurant_id INTEGER NOT NULL REFERENCES restaurants(id) ON DELETE CASCADE,
    starts_on TEXT NOT NULL,
    ends_on TEXT,
    PRIMARY KEY (restaurant_id, starts_on),
    CHECK (ends_on IS NULL OR date(ends_on) > date(starts_on))
);

CREATE TABLE dish_lists (
    id INTEGER PRIMARY KEY,
    restaurant_id INTEGER NOT NULL REFERENCES restaurants(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    description TEXT,
    UNIQUE (restaurant_id, name)
);

CREATE TABLE dishes (
    id INTEGER PRIMARY KEY,
    restaurant_id INTEGER NOT NULL REFERENCES restaurants(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    image_url TEXT,
    ingredients TEXT NOT NULL,
    allergens TEXT,
    price_cents INTEGER NOT NULL CHECK (price_cents > 0),
    discount_percentage INTEGER NOT NULL DEFAULT 0
        CHECK (discount_percentage BETWEEN 0 AND 100),
    UNIQUE (restaurant_id, title)
);

CREATE TABLE list_dishes (
    list_id INTEGER NOT NULL REFERENCES dish_lists(id) ON DELETE CASCADE,
    dish_id INTEGER NOT NULL REFERENCES dishes(id) ON DELETE CASCADE,
    PRIMARY KEY (list_id, dish_id)
);

CREATE TABLE vehicles (
    frame_number TEXT PRIMARY KEY,
    kind TEXT NOT NULL CHECK (kind IN ('bicycle', 'electric_bicycle', 'scooter')),
    description TEXT NOT NULL,
    autonomy_km REAL,
    CHECK (kind != 'scooter' OR autonomy_km IS NOT NULL),
    CHECK (autonomy_km IS NULL OR autonomy_km > 0)
);

CREATE TABLE riders (
    id TEXT PRIMARY KEY,
    email TEXT NOT NULL UNIQUE,
    current_position TEXT NOT NULL,
    status TEXT NOT NULL CHECK (status IN ('available', 'busy', 'off_duty', 'paused')),
    vehicle_frame TEXT NOT NULL REFERENCES vehicles(frame_number)
);

CREATE TABLE orders (
    id INTEGER PRIMARY KEY,
    user_email TEXT NOT NULL REFERENCES users(email),
    restaurant_id INTEGER NOT NULL REFERENCES restaurants(id),
    discount_code TEXT REFERENCES discount_codes(code),
    ordered_at TEXT NOT NULL,
    status TEXT NOT NULL CHECK (status IN ('created', 'accepted', 'assigned', 'delivered', 'cancelled')),
    total_cents INTEGER NOT NULL CHECK (total_cents >= 0)
);

CREATE TABLE order_items (
    order_id INTEGER NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    dish_id INTEGER NOT NULL REFERENCES dishes(id),
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    unit_price_cents INTEGER NOT NULL CHECK (unit_price_cents > 0),
    PRIMARY KEY (order_id, dish_id)
);

CREATE TABLE deliveries (
    order_id INTEGER PRIMARY KEY REFERENCES orders(id) ON DELETE CASCADE,
    rider_id TEXT NOT NULL REFERENCES riders(id),
    assigned_at TEXT NOT NULL,
    delivered_at TEXT,
    tip_cents INTEGER NOT NULL DEFAULT 0 CHECK (tip_cents >= 0),
    CHECK (delivered_at IS NULL OR datetime(delivered_at) >= datetime(assigned_at))
);

CREATE TABLE restaurant_reviews (
    order_id INTEGER PRIMARY KEY REFERENCES orders(id) ON DELETE CASCADE,
    rating INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment TEXT,
    reviewed_at TEXT NOT NULL
);

CREATE TABLE rider_reviews (
    order_id INTEGER PRIMARY KEY REFERENCES deliveries(order_id) ON DELETE CASCADE,
    rating INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment TEXT,
    reviewed_at TEXT NOT NULL
);

CREATE TABLE messages (
    id INTEGER PRIMARY KEY,
    order_id INTEGER NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    sent_at TEXT NOT NULL,
    sender_kind TEXT NOT NULL CHECK (sender_kind IN ('user', 'restaurant', 'rider')),
    recipient_kind TEXT NOT NULL CHECK (recipient_kind IN ('user', 'restaurant', 'rider')),
    content TEXT NOT NULL,
    CHECK (sender_kind <> recipient_kind)
);

CREATE TABLE support_tickets (
    id INTEGER PRIMARY KEY,
    user_email TEXT NOT NULL REFERENCES users(email),
    order_id INTEGER REFERENCES orders(id),
    ticket_type TEXT NOT NULL CHECK (ticket_type IN ('request', 'report', 'complaint')),
    description TEXT NOT NULL,
    status TEXT NOT NULL CHECK (status IN ('open', 'closed')),
    opened_at TEXT NOT NULL,
    closed_at TEXT,
    CHECK ((status = 'open' AND closed_at IS NULL) OR (status = 'closed' AND closed_at IS NOT NULL))
);

CREATE TABLE leaderboard_entries (
    period TEXT NOT NULL,
    leaderboard_type TEXT NOT NULL CHECK (leaderboard_type IN ('fastest_riders', 'popular_foods', 'top_restaurants', 'top_spenders')),
    rank INTEGER NOT NULL CHECK (rank > 0),
    subject TEXT NOT NULL,
    score REAL NOT NULL,
    PRIMARY KEY (period, leaderboard_type, rank)
);

CREATE VIEW restaurant_ratings AS
SELECT r.id AS restaurant_id,
       r.name,
       ROUND(AVG(rr.rating), 2) AS average_rating,
       COUNT(rr.order_id) AS review_count
FROM restaurants AS r
LEFT JOIN orders AS o ON o.restaurant_id = r.id
LEFT JOIN restaurant_reviews AS rr ON rr.order_id = o.id
GROUP BY r.id, r.name;

CREATE VIEW rider_performance AS
SELECT r.id AS rider_id,
       COUNT(d.delivered_at) AS delivered_orders,
       ROUND(AVG((julianday(d.delivered_at) - julianday(d.assigned_at)) * 24 * 60), 1) AS average_minutes
FROM riders AS r
LEFT JOIN deliveries AS d ON d.rider_id = r.id
GROUP BY r.id;

CREATE TRIGGER prevent_late_cancellation
BEFORE UPDATE OF status ON orders
WHEN NEW.status = 'cancelled'
 AND EXISTS (SELECT 1 FROM deliveries WHERE order_id = OLD.id)
BEGIN
    SELECT RAISE(ABORT, 'an assigned order cannot be cancelled');
END;

CREATE TRIGGER review_only_delivered_restaurant
BEFORE INSERT ON restaurant_reviews
WHEN (SELECT status FROM orders WHERE id = NEW.order_id) <> 'delivered'
BEGIN
    SELECT RAISE(ABORT, 'only delivered orders can be reviewed');
END;

CREATE TRIGGER review_only_delivered_rider
BEFORE INSERT ON rider_reviews
WHEN (SELECT status FROM orders WHERE id = NEW.order_id) <> 'delivered'
BEGIN
    SELECT RAISE(ABORT, 'only delivered orders can be reviewed');
END;

COMMIT;
