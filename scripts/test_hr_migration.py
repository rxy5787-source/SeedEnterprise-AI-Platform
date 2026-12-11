import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch
import subprocess
import start_hr_demo as hr

class MigrationSafety(unittest.TestCase):
    def setUp(self):
        self.tmp=tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root=Path(self.tmp.name)
        for name,value in [('RUNTIME',self.root),('sql',None),('reachable',None),('command',None)]:
            p=patch.object(hr,name,value) if name=='RUNTIME' else patch.object(hr,name)
            obj=p.start();self.addCleanup(p.stop)
            if name=='sql':obj.return_value=[f'{hr.SCHEMA}\t43306']
            if name=='reachable':obj.return_value=False
        for name in ['check_output','run']:
            p=patch.object(hr.subprocess,name);obj=p.start();self.addCleanup(p.stop)
        hr.subprocess.check_output.return_value='V023 APPLIED\nV024 PENDING migration.sql\n'
        p=patch.object(hr.shutil,'which',return_value='mysqldump');p.start();self.addCleanup(p.stop)
    def dump(self,args,**kwargs):
        target=next(a.split('=',1)[1] for a in args if a.startswith('--result-file='))
        Path(target).write_text('backup',encoding='utf-8')
    def test_current_skips_backup(self):
        hr.subprocess.check_output.return_value='V029 APPLIED\n'
        hr.upgrade_existing_database()
        hr.subprocess.run.assert_not_called()
        self.assertEqual(hr.command.call_args.args[-1],'--require-current')
    def test_pending_backup_then_apply(self):
        hr.subprocess.run.side_effect=self.dump
        hr.upgrade_existing_database()
        self.assertEqual(len(list(self.root.glob('*.sql'))),1)
        self.assertEqual([c.args[-1] for c in hr.command.call_args_list],['--apply','--require-current'])
    def test_backup_failure_blocks_apply(self):
        hr.subprocess.run.side_effect=subprocess.CalledProcessError(1,['mysqldump'])
        with self.assertRaises(subprocess.CalledProcessError):hr.upgrade_existing_database()
        hr.command.assert_not_called()
    def test_empty_backup_blocks_apply(self):
        with self.assertRaises(SystemExit):hr.upgrade_existing_database()
        hr.command.assert_not_called()
    def test_invalid_history_blocks_backup(self):
        hr.subprocess.check_output.side_effect=subprocess.CalledProcessError(1,['migration'])
        with self.assertRaises(subprocess.CalledProcessError):hr.upgrade_existing_database()
        hr.subprocess.run.assert_not_called();hr.command.assert_not_called()
    def test_wrong_database_blocks_upgrade(self):
        hr.sql.return_value=['other\t43306']
        with self.assertRaises(SystemExit):hr.upgrade_existing_database()
        hr.subprocess.check_output.assert_not_called()
    def test_running_application_blocks_upgrade(self):
        hr.reachable.return_value=True
        with self.assertRaises(SystemExit):hr.upgrade_existing_database()
        hr.subprocess.check_output.assert_not_called()
    def test_apply_failure_blocks_verification(self):
        hr.subprocess.run.side_effect=self.dump
        hr.command.side_effect=subprocess.CalledProcessError(1,['migration'])
        with self.assertRaises(subprocess.CalledProcessError):hr.upgrade_existing_database()
        self.assertEqual(hr.command.call_count,1)
        self.assertEqual(len(list(self.root.glob('*.sql'))),1)

if __name__=='__main__':
    hr.configure_console()
    unittest.main()
