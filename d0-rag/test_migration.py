import sqlite3
import unittest
import hashlib
import server

class MigrationTests(unittest.TestCase):
    def setUp(self):
        self.db = sqlite3.connect(":memory:")
        self.db.row_factory = sqlite3.Row
        self.db.execute("PRAGMA foreign_keys=ON")

    def tearDown(self):
        self.db.close()

    def test_fresh_and_repeat(self):
        server.migrate(self.db)
        server.migrate(self.db)
        self.assertEqual(self.db.execute("PRAGMA integrity_check").fetchone()[0], "ok")
        self.assertIn("assistant_key", {r[1] for r in self.db.execute("PRAGMA table_info(chat_session)")})

    def test_legacy_preserves_data(self):
        self.db.executescript(server.SCHEMA)
        self.db.execute("INSERT INTO library VALUES(1,1,2,'legacy')")
        self.db.execute("INSERT INTO document VALUES(1,1,'old.txt','old content')")
        self.db.commit()
        server.migrate(self.db)
        server.migrate(self.db)
        self.assertEqual(self.db.execute("SELECT content_hash FROM document").fetchone()[0], hashlib.sha256(b"old content").hexdigest())
        self.assertEqual(self.db.execute("SELECT name FROM library").fetchone()[0], "legacy")
        server.check_library(self.db, 1, (1,2))
        with self.assertRaises(server.Problem):
            server.check_library(self.db, 1, (1,3))
        self.assertEqual(self.db.execute("PRAGMA foreign_key_check").fetchall(), [])

if __name__ == "__main__":
    unittest.main()
