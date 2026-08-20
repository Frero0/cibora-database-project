PRAGMA foreign_keys = ON;

-- 1. Orders placed by one user, from the most expensive.
SELECT id AS order_id, ordered_at, status, ROUND(total_cents / 100.0, 2) AS total_eur
FROM orders
WHERE user_email = 'mario.rossi@example.com'
ORDER BY total_cents DESC;

-- 2. Restaurant with the highest average rating.
SELECT name, average_rating, review_count
FROM restaurant_ratings
WHERE review_count > 0
ORDER BY average_rating DESC, review_count DESC
LIMIT 1;

-- 3. Number of reviewed orders by sentiment.
SELECT CASE
           WHEN rating >= 4 THEN 'positive'
           WHEN rating = 3 THEN 'neutral'
           ELSE 'negative'
       END AS sentiment,
       COUNT(*) AS orders
FROM restaurant_reviews
GROUP BY sentiment
ORDER BY orders DESC, sentiment;

-- 4. Number of dishes in each list.
SELECT r.name AS restaurant, dl.name AS list_name, COUNT(ld.dish_id) AS dishes
FROM dish_lists AS dl
JOIN restaurants AS r ON r.id = dl.restaurant_id
LEFT JOIN list_dishes AS ld ON ld.list_id = dl.id
GROUP BY dl.id, r.name, dl.name
ORDER BY dishes DESC, restaurant, list_name;

-- 5. Rider with the most deliveries. The view avoids duplicating order totals.
SELECT rider_id, delivered_orders, average_minutes
FROM rider_performance
ORDER BY delivered_orders DESC, average_minutes ASC
LIMIT 1;

-- 6. Vehicle type used by the largest number of riders.
SELECT v.kind AS vehicle_type, COUNT(*) AS riders
FROM riders AS r
JOIN vehicles AS v ON v.frame_number = r.vehicle_frame
GROUP BY v.kind
ORDER BY riders DESC, vehicle_type
LIMIT 1;
