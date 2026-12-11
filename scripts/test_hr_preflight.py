"""Isolated preflight tests; no actual service or database access."""
import sys
import io
import types
import unittest
from pathlib import Path
from unittest.mock import patch

bootstrap = types.ModuleType("bootstrap_db")
bootstrap.password_hash = lambda _: None
seed = types.ModuleType("seed_hr_demo")
seed.ROLES = {}
seed.SCHEMA = "seed_hr_demo"
seed.sql = lambda *_: None
platform = types.ModuleType("start_seed_platform")
platform.ROOT = Path(".")
platform.reachable = lambda _: False
with patch.dict(sys.modules, {"bootstrap_db": bootstrap, "seed_hr_demo": seed,
                              "start_seed_platform": platform}):
    import start_hr_demo as hr

class PreflightTests(unittest.TestCase):
    def test_legacy_console(self):
        with io.TextIOWrapper(io.BytesIO(), encoding='cp1252') as output:
            with patch.object(sys, 'stdout', output), patch.object(sys, 'stderr', output):
                hr.configure_console()
                hr.check_environment()
                output.flush()
                self.assertTrue(output.buffer.getvalue())

    def setUp(self):
        self.addCleanup(patch.stopall)
        output = io.StringIO()
        patch.object(sys, 'stdout', output).start()
        patch.dict(hr.os.environ, {}, clear=True).start()
        self.which = patch.object(hr.shutil, "which", return_value="/mock/tool").start()
        self.ports = patch.object(hr, "reachable", side_effect=lambda p: p in (43306,46379,11434,48134)).start()

    def test_healthy(self):
        hr.check_environment()

    def test_missing_tools(self):
        self.which.return_value = None
        with self.assertRaises(SystemExit) as error:
            hr.check_environment()
        for name in ("Git", "MySQL", "Node.js"):
            self.assertIn(name, str(error.exception))

    def test_multiple_ports(self):
        self.ports.side_effect = lambda p: p in (48180,45173)
        with self.assertRaises(SystemExit) as error:
            hr.check_environment()
        for port in (48180,45173,43306,46379,11434,48134):
            self.assertIn(str(port), str(error.exception))

    def test_check_no_writes(self):
        with patch.object(sys, "argv", ["start_hr_demo.py", "--check"]), patch.object(hr, "configure_environment"), patch.object(hr, "prepare_artifacts") as build, patch.object(hr, "prepare_database") as db, patch.object(hr, "command") as command, patch.object(hr, "sql") as sql, patch.object(hr, "RUNTIME") as runtime, patch.object(hr.subprocess, "Popen") as popen:
            hr.main()
            for mock in (build, db, command, sql, popen, runtime.mkdir):
                mock.assert_not_called()

if __name__ == "__main__":
    unittest.main()
