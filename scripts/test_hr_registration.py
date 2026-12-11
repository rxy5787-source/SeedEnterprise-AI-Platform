import unittest
from unittest.mock import Mock, patch

import start_hr_demo as hr


class RegistrationSafety(unittest.TestCase):
    def setUp(self):
        self.schema = patch.object(hr, "SCHEMA", "seed_hr_demo")
        self.schema.start()
        self.addCleanup(self.schema.stop)
        self.sql_patch = patch.object(hr, "sql")
        self.sql = self.sql_patch.start()
        self.addCleanup(self.sql_patch.stop)
        self.backup_patch = patch.object(hr, "backup_database")
        self.backup = self.backup_patch.start()
        self.addCleanup(self.backup_patch.stop)
        self.calls = Mock()
        self.calls.attach_mock(self.sql, "sql")
        self.calls.attach_mock(self.backup, "backup")

    def test_missing_default_is_added_after_backup_and_verified(self):
        self.sql.side_effect = [["seed_hr_demo\t43306"], [], [], ["23\ttrue"]]
        hr.configure_registration()
        calls = self.calls.mock_calls
        self.assertEqual([call[0] for call in calls], ["sql", "sql", "backup", "sql", "sql"])
        self.assertIn("deleted=b'0'", calls[1].args[0])
        self.assertIn("NOT EXISTS", calls[3].args[0])
        self.assertIn("DATABASE()='seed_hr_demo'", calls[3].args[0])
        self.assertNotIn("UPDATE infra_config", calls[3].args[0])

    def test_existing_enabled_or_disabled_is_preserved(self):
        for value in ("true", "false"):
            with self.subTest(value=value):
                self.sql.reset_mock()
                self.sql.side_effect = [["seed_hr_demo\t43306"], [f"17\t{value}"]]
                hr.configure_registration()
                self.assertEqual(self.sql.call_count, 2)
        self.backup.assert_not_called()

    def test_duplicate_or_invalid_value_does_not_write(self):
        for rows in (["17\ttrue", "18\tfalse"], ["17\tyes"], ["17"]):
            with self.subTest(rows=rows):
                self.sql.reset_mock()
                self.sql.side_effect = [["seed_hr_demo\t43306"], rows]
                with self.assertRaises(SystemExit):
                    hr.configure_registration()
                self.assertEqual(self.sql.call_count, 2)
        self.backup.assert_not_called()

    def test_backup_failure_prevents_insert(self):
        self.sql.side_effect = [["seed_hr_demo\t43306"], []]
        self.backup.side_effect = OSError("backup failed")
        with self.assertRaises(OSError):
            hr.configure_registration()
        self.assertEqual(self.sql.call_count, 2)

    def test_wrong_database_or_verify_schema_cannot_write(self):
        self.sql.return_value = ["seed_b0_dev\t43306"]
        with self.assertRaises(SystemExit):
            hr.configure_registration()
        self.sql.assert_called_once()
        self.sql.reset_mock()
        with patch.object(hr, "SCHEMA", "seed_hr_demo_verify"):
            hr.configure_registration()
        self.sql.assert_not_called()
        self.backup.assert_not_called()


if __name__ == "__main__":
    unittest.main()
