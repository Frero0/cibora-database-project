from pathlib import Path
import sqlite3
import unittest


ROOT = Path(__file__).resolve().parents[1]


class CiboraDatabaseTests(unittest.TestCase):
    def setUp(self):
        self.db = sqlite3.connect(":memory:")
        self.db.execute("PRAGMA foreign_keys = ON")
        for script in ("01_schema.sql", "02_seed.sql"):
            self.db.executescript((ROOT / "sql" / script).read_text(encoding="utf-8"))

    def tearDown(self):
        self.db.close()

    def scalar(self, query, params=()):
        return self.db.execute(query, params).fetchone()[0]

    def test_seed_has_no_foreign_key_violations(self):
        self.assertEqual(self.db.execute("PRAGMA foreign_key_check").fetchall(), [])

    def test_seed_contains_expected_core_records(self):
        self.assertEqual(self.scalar("SELECT COUNT(*) FROM users"), 3)
        self.assertEqual(self.scalar("SELECT COUNT(*) FROM restaurants"), 3)
        self.assertEqual(self.scalar("SELECT COUNT(*) FROM orders"), 4)

    def test_phone_must_have_exactly_ten_digits(self):
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute(
                "INSERT INTO users VALUES (?, ?, ?, ?, ?, CURRENT_TIMESTAMP)",
                ("bad@example.com", "Bad Phone", "12AB", "hash", "Test Street"),
            )

    def test_wallet_cannot_be_negative(self):
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute(
                "INSERT INTO wallets VALUES (?, ?, ?)",
                ("giulia.verdi@example.com", "SECOND", -1),
            )

    def test_scooter_requires_autonomy(self):
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute(
                "INSERT INTO vehicles VALUES ('SCOOT-X', 'scooter', 'Test', NULL)"
            )

    def test_assigned_order_cannot_be_cancelled(self):
        with self.assertRaisesRegex(sqlite3.IntegrityError, "cannot be cancelled"):
            self.db.execute("UPDATE orders SET status = 'cancelled' WHERE id = 1")

    def test_unassigned_order_can_be_cancelled(self):
        self.db.execute("UPDATE orders SET status = 'cancelled' WHERE id = 4")
        self.assertEqual(self.scalar("SELECT status FROM orders WHERE id = 4"), "cancelled")

    def test_review_requires_delivered_order(self):
        with self.assertRaisesRegex(sqlite3.IntegrityError, "only delivered"):
            self.db.execute(
                "INSERT INTO restaurant_reviews VALUES (4, 5, 'Too early', CURRENT_TIMESTAMP)"
            )

    def test_best_restaurant_query(self):
        row = self.db.execute(
            "SELECT name, average_rating FROM restaurant_ratings "
            "WHERE review_count > 0 ORDER BY average_rating DESC LIMIT 1"
        ).fetchone()
        self.assertEqual(row, ("Pizza al Taglio", 5.0))

    def test_rider_performance_is_derived_without_redundant_total(self):
        row = self.db.execute(
            "SELECT rider_id, delivered_orders FROM rider_performance "
            "ORDER BY delivered_orders DESC LIMIT 1"
        ).fetchone()
        self.assertEqual(row, ("R-001", 2))

    def test_user_delete_cascades_to_wallet(self):
        self.db.execute(
            "INSERT INTO users VALUES (?, ?, ?, ?, ?, CURRENT_TIMESTAMP)",
            ("temp@example.com", "Temporary User", "3338887766", "hash", "Test Street"),
        )
        self.db.execute(
            "INSERT INTO wallets VALUES ('temp@example.com', 'TEMP-ACCOUNT', 100)"
        )
        self.db.execute("DELETE FROM users WHERE email = 'temp@example.com'")
        self.assertEqual(
            self.scalar("SELECT COUNT(*) FROM wallets WHERE user_email = 'temp@example.com'"),
            0,
        )

    def test_user_with_orders_cannot_be_deleted(self):
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute("DELETE FROM users WHERE email = 'giulia.verdi@example.com'")


if __name__ == "__main__":
    unittest.main()
