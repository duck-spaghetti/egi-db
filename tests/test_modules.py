"""Protect the Sqitch-to-module boundary without requiring a database."""
from pathlib import Path
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'scripts'))
from modules import candidates, replacements
from plan import current_changes, modules, plan_changes


class ModuleTests(unittest.TestCase):
    """Check active paths, archived scripts and the narrow edit format."""

    def setUp(self):
        """Create a valid single-change example private to each test."""
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        self.plan = self.root / 'sqitch.plan'
        self.plan.write_text('001_demo\n')
        self.path = self.root / 'sql/demo/read.sql'
        self.path.parent.mkdir(parents=True)
        self.path.write_text('SELECT 1;\n')
        for phase in ('deploy', 'revert', 'verify'):
            (self.root / phase).mkdir()
            (self.root / phase / '001_demo.sql').write_text('SELECT 1;\n')
        self.deploy = self.root / 'deploy/001_demo.sql'
        self.include = '\\ir ../sql/demo/read.sql\n'
        self.deploy.write_text(self.include)

    def test_includes(self):
        """Reject dangling, indirect, ambiguous and unowned module paths."""
        self.assertEqual(list(modules(self.root, ['001_demo'])), ['sql/demo/read.sql'])
        for text in ('', self.include * 2, '\\i ../sql/demo/read.sql', '\\ir ../../other.sql',
                     '\\ir ../sql/demo/absent.sql', 'CREATE FUNCTION api.f()'):
            with self.subTest(text=text), self.assertRaises((ValueError, FileNotFoundError)):
                self.deploy.write_text(text)
                modules(self.root, ['001_demo'])

    def test_module_cannot_control_transactions(self):
        """Keep nesting and transaction commands outside the included files."""
        for body in ('', '\\ir other.sql', 'commit;', '  BEGIN;', 'ROLLBACK;'):
            with self.subTest(body=body), self.assertRaises(ValueError):
                self.path.write_text(body)
                modules(self.root, ['001_demo'])

    def test_rework(self):
        """Each repeated change needs its own intervening tag and archived script."""
        self.plan.write_text('001_demo\n@v1\n001_demo\n@v2\n001_demo\n')
        for tag in ('@v1', '@v2'):
            with self.assertRaises(ValueError):
                plan_changes(self.root)
            self.deploy.with_name('001_demo' + tag + '.sql').write_text('SELECT 1;\n')
        ordered = plan_changes(self.root)
        self.assertEqual(ordered, ['001_demo@v1', '001_demo@v2', '001_demo'])
        self.assertEqual(current_changes(ordered), ['001_demo'])
        with self.assertRaises(FileNotFoundError):
            modules(self.root, ordered)
        for text in ('001_demo\n@v1\n@v1', '001_demo\n@../path', '@v1\n001_demo'):
            self.plan.write_text(text)
            with self.assertRaises(ValueError):
                plan_changes(self.root)

    def test_eligible(self):
        """Expose current definitions only, excluding grants and superseded policy stubs."""
        available = candidates(ROOT, plan_changes(ROOT))
        self.assertIn('sql/transports/trips.sql', available)
        self.assertIn('sql/catalogue/correction_019.sql', available)
        self.assertIn('sql/catalogue/history.sql', available)
        self.assertNotIn('sql/catalogue/resolution.sql', available)
        self.assertNotIn('sql/preparation/decisions.sql', available)
        self.assertNotIn('sql/preparation/decisions_019.sql', available)
        self.assertIn('sql/preparation/decisions_020.sql', available)
        self.assertNotIn('sql/sources/snapshots.sql', available)
        self.assertNotIn('sql/transports/permissions.sql', available)
        example = available['sql/transports/trips.sql']
        self.assertTrue(example.startswith('CREATE OR REPLACE FUNCTION'))
        self.assertEqual(replacements(example)[0][1], example)
        self.assertEqual(replacements(example + '\nDROP TABLE private;'), [])
        self.assertEqual(replacements('CREATE TABLE x(i int);\n' + example), [])
