import sys
import types
import unittest
import tempfile
import subprocess
from pathlib import Path
from unittest.mock import patch

stub = types.ModuleType('start_seed_platform')
stub.ROOT = Path('.')
stub.reachable = lambda port: False
with patch.dict(sys.modules, {'start_seed_platform': stub}):
    import update_hr_demo as updater

class UpdateSafety(unittest.TestCase):
    def git(self, cwd, *args):
        return subprocess.check_output(['git', *args], cwd=cwd, stderr=subprocess.STDOUT, text=True).strip()

    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        root = Path(self.tmp.name)
        self.remote = root / 'remote'
        self.remote.mkdir()
        self.git(self.remote, 'init', '-b', 'main')
        self.configure(self.remote)
        self.commit(self.remote, 'initial')
        self.local = root / 'local'
        self.git(root, 'clone', str(self.remote), str(self.local))
        self.configure(self.local)
        self.addCleanup(patch.stopall)
        patch.object(updater, 'ROOT', self.local).start()
        patch.object(updater, 'reachable', return_value=False).start()

    def configure(self, cwd):
        self.git(cwd, 'config', 'user.email', 'test@example.invalid')
        self.git(cwd, 'config', 'user.name', 'Test')

    def commit(self, cwd, value):
        (cwd / 'sample.txt').write_text(value, encoding='utf-8')
        self.git(cwd, 'add', 'sample.txt')
        self.git(cwd, 'commit', '-m', value)

    def test_fast_forward(self):
        self.commit(self.remote, 'remote update')
        updater.main()
        self.assertEqual(self.git(self.local, 'rev-parse', 'HEAD'), self.git(self.remote, 'rev-parse', 'HEAD'))

    def test_dirty(self):
        (self.local / 'sample.txt').write_text('local edit')
        with self.assertRaises(SystemExit): updater.main()
        self.assertEqual((self.local / 'sample.txt').read_text(), 'local edit')

    def test_untracked(self):
        (self.local / 'notes.txt').write_text('keep')
        with self.assertRaises(SystemExit): updater.main()
        self.assertEqual((self.local / 'notes.txt').read_text(), 'keep')

    def test_wrong_branch(self):
        self.git(self.local, 'switch', '-c', 'other')
        with self.assertRaises(SystemExit): updater.main()
        self.assertEqual(self.git(self.local, 'branch', '--show-current'), 'other')

    def test_port_occupied(self):
        updater.reachable.return_value = True
        with self.assertRaises(SystemExit): updater.main()

    def test_divergence(self):
        self.commit(self.local, 'local commit')
        self.commit(self.remote, 'remote commit')
        before = self.git(self.local, 'rev-parse', 'HEAD')
        with self.assertRaises(subprocess.CalledProcessError): updater.main()
        self.assertEqual(self.git(self.local, 'rev-parse', 'HEAD'), before)

    def test_local_ahead(self):
        self.commit(self.local, 'local commit')
        before = self.git(self.local, 'rev-parse', 'HEAD')
        with self.assertRaises(SystemExit): updater.main()
        self.assertEqual(self.git(self.local, 'rev-parse', 'HEAD'), before)

if __name__ == '__main__':
    unittest.main()
