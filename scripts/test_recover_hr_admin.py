"""Run: python -m unittest discover -s scripts -p test_recover_hr_admin.py
Mocked database only; no local database or credentials required.
"""
import sys
import unittest
from unittest.mock import MagicMock, patch
import recover_hr_admin as recovery


class RecoveryTests(unittest.TestCase):
    def run_case(self, rows=((1, "oldhash"),), roles=1, apply=False,
                 confirmation="RECOVER", rowcount=1, passwords=None):
        conn = MagicMock()
        cursor = conn.cursor.return_value.__enter__.return_value
        cursor.fetchone.side_effect = [("seed_hr_demo",), (roles,)]
        cursor.fetchall.return_value = rows
        cursor.rowcount = rowcount
        mysql = MagicMock()
        mysql.connect.return_value = conn
        bcrypt = MagicMock()
        bcrypt.checkpw.return_value = False
        bcrypt.hashpw.return_value = b"newhash"
        argv = ["recover", "--port", "3306", "--db-user", "test"]
        if apply:
            argv.append("--apply")
        error = None
        with patch.dict(sys.modules, {"pymysql": mysql, "bcrypt": bcrypt}), \
             patch.object(sys, "argv", argv), \
             patch("builtins.input", return_value=confirmation), \
             patch.object(recovery.getpass, "getpass", side_effect=passwords or
                          ["db", "temporary-password", "temporary-password"]):
            try:
                recovery.main()
            except RuntimeError as exc:
                error = exc
        conn.rollback.assert_called_once()
        conn.close.assert_called_once()
        return conn, cursor, error

    def test_preview_never_updates_or_locks(self):
        conn, cursor, error = self.run_case()
        self.assertIsNone(error)
        conn.commit.assert_not_called()
        for call in cursor.execute.call_args_list:
            self.assertNotIn("UPDATE", call.args[0].upper())

    def test_missing_or_ambiguous_account(self):
        for rows in ((), ((1, "a"), (2, "b"))):
            conn, _, error = self.run_case(rows=rows, apply=True)
            self.assertIsNotNone(error)
            conn.commit.assert_not_called()

    def test_missing_role(self):
        conn, _, error = self.run_case(roles=0, apply=True)
        self.assertIsNotNone(error)
        conn.commit.assert_not_called()

    def test_cancel(self):
        conn, _, error = self.run_case(apply=True, confirmation="NO")
        self.assertIsNotNone(error)
        conn.commit.assert_not_called()

    def test_password_mismatch(self):
        conn, _, error = self.run_case(apply=True, passwords=["db", "one", "two"])
        self.assertIsNotNone(error)
        conn.commit.assert_not_called()

    def test_conflicting_update(self):
        conn, _, error = self.run_case(apply=True, rowcount=0)
        self.assertIsNotNone(error)
        conn.commit.assert_not_called()

    def test_success_scoped_update(self):
        conn, cursor, error = self.run_case(apply=True)
        self.assertIsNone(error)
        conn.commit.assert_called_once()
        sql, params = cursor.execute.call_args.args
        self.assertIn("tenant_id=1", sql)
        self.assertIn("username='admin'", sql)
        self.assertEqual(params, ("{initial}newhash", 1, "oldhash"))


if __name__ == "__main__":
    unittest.main()
