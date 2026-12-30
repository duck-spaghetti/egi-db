"""Prove the inventory boundary, catalogue extraction and drift diagnostics."""
from contextlib import redirect_stderr
from io import StringIO
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'scripts'))
from devtools_source import source
source(ROOT)
from devchecks.resources import OwnedCluster, ResourceRun
from db_inventory import live
from db_inventory.model import annotate, references
from inventory import DOCS, differences, run
from plan import plan_changes
from vault import heading


class InventoryTests(unittest.TestCase):
    """Check the public command and reproducibility without consumer repositories."""

    def test_missing_binary(self):
        """Missing prerequisites block the check before allocation."""
        result = subprocess.run([sys.executable, ROOT / 'scripts/inventory.py', '--check'],
                                env={**os.environ, 'EGI_PG_BIN': str(ROOT / 'absent')},
                                text=True, capture_output=True)
        self.assertEqual(result.returncode, 2, result.stderr)
        self.assertIn('blocked', result.stderr)

    def test_ambiguous_calls(self):
        """An interpolated name cannot resolve to a particular overload."""
        lookup = {'app.f': ['routine:app.f(text)', 'routine:app.f(integer)']}
        self.assertEqual(list(references("EXECUTE 'select app.' || name", lookup)), [])
        edges = list(references('SELECT app.f(x)', lookup))
        self.assertEqual([edge[2] for edge in edges], ['ambiguous', 'ambiguous'])

    def test_invalid_review(self):
        """Neither unclassified identities nor stale annotations are silently accepted."""
        review = {'sources': {}, 'calls': {}, 'decisions': {}}
        with self.assertRaisesRegex(ValueError, 'Missing classification'):
            annotate({'table:test.t': {}}, review)
        review['decisions']['table:test.old'] = ['unknown', 'review']
        with self.assertRaisesRegex(ValueError, 'Orphaned'):
            annotate({}, review)

    def test_reviewed_dependency(self):
        """Refuse removed or downgraded links even if the caller still exists."""
        caller, target = 'routine:app.caller()', 'routine:app.helper()'
        edge = {'source': caller, 'relation': 'calls', 'confidence': 'inferred'}
        review = {'sources': {}, 'calls': {}, 'decisions': {
            caller: ['unknown', 'Inspect clients'], target: ['internal', edge]}}
        objects = {caller: {'links': [('calls', target, 'inferred')]}, target: {}}
        annotate(objects, review)
        self.assertIn(caller, objects[target]['reason'])
        for links in ([], [('calls', target, 'ambiguous')], [('reads', target, 'inferred')]):
            objects[caller]['links'] = links
            with self.assertRaisesRegex(ValueError, 'Stale dependency'):
                annotate(objects, review)
        review['decisions'][target][1] = objects[target]['reason']
        with self.assertRaisesRegex(ValueError, 'Invalid rationale'):
            annotate(objects, review)

    def test_plan_order(self):
        """All native checks use full names and reject unsupported or duplicate entries."""
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            path = root / 'sqitch.plan'
            path.write_text('%project=probe\n# example\n168_data-fix\n104_history [168_data-fix]\n')
            self.assertEqual(plan_changes(root), ['168_data-fix', '104_history'])
            for invalid in ('', '001_test\n001_test', '123_bad/path', 'other'):
                path.write_text(invalid)
                with self.assertRaises(ValueError):
                    plan_changes(root)

    def test_map_optional_calls(self):
        """Keep provider-guarded examples distinct from ordinary directory calls."""
        calls = json.loads((ROOT / 'legacy/docs/database/usage.json').read_text())['calls']
        for name in ('catalogue_field_evidence', 'map_report_targets', 'submit_contextual_private_report',
                     'read_contextual_private_report', 'read_private_report_management'):
            matches = [v['map'] for k, v in calls.items() if k.startswith('routine:editorial.' + name + '(')]
            self.assertTrue(matches, name)
            for modes in matches:
                self.assertEqual(set(modes), {'optional call'}, name)
        self.assertIn('call', calls['routine:api.directory_snapshot(uuid,text,jsonb,timestamp with time zone,boolean)']['map'])

    def test_object_diagnostics(self):
        """Report additions and removals by identity even when totals match."""
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / 'inventory.json'
            path.write_text('{"objects":{"old":{}}}')
            changes = list(differences(path.parent, {path.name: '{"objects":{"new":{}}}'}))
            self.assertIn('removed old', changes)
            self.assertIn('added new', changes)

    def test_visible_text_contracts(self):
        """Point the shared input rule at all three owning guides."""
        page, = (DOCS / 'inventory').glob('routine-access-visible-text-*.md')
        for guide in ('editorial', 'sync-json', 'sources'):
            self.assertIn(f'(../../contracts/{guide}.md)', page.read_text())
        self.assertNotIn('(../../contracts/publication.md)', page.read_text())

    def test_generated_links(self):
        """Resolve local inventory pages, SQL references and every object anchor."""
        directory = DOCS / 'inventory'
        anchors = {}
        for page in directory.glob('*.md'):
            content = page.read_text()
            for target in re.findall(r'\]\(([^)]+)\)', content):
                relative, _, fragment = target.partition('#')
                path = directory / relative
                self.assertTrue(path.is_file(), (page, path))
                if fragment:
                    if path not in anchors:
                        titles = re.findall(r'^#+ (.+)$', path.read_text(), re.M)
                        anchors[path] = {heading(title) for title in titles}
                    self.assertIn(fragment, anchors[path], page)

    def test_native_inventory(self):
        """Check evidence preservation, signatures, grants and actual SQL drift."""
        binary = Path(os.environ.get('EGI_PG_BIN', '/Library/PostgreSQL/18/bin'))
        with tempfile.TemporaryDirectory() as tmp, patch.dict(os.environ, {
                'PGHOST': '/invalid', 'PGPORT': '1', 'PGDATABASE': 'invalid'}):
            docs = Path(tmp)
            evidence = docs / 'usage.json'
            shutil.copyfile(DOCS / 'usage.json', evidence)
            with OwnedCluster(ROOT, binary, 65432, 'egi_inventory') as cluster:
                history = live.deploy(cluster)
                clean = live.read_catalogue(cluster, history)
                self.assertEqual(run(clean, docs, True), 0)
                self.assertEqual(evidence.read_bytes(), (DOCS / 'usage.json').read_bytes())
                files = {f.name: f.read_bytes() for f in (docs / 'inventory').iterdir()}
                catalog = json.loads(files['inventory.json'])['objects']
                version = catalog['table:transports.versions']
                self.assertEqual(version['owner'], 'egi_core_owner')
                self.assertEqual(version['changes'][0]['change'], '003_transports')
                lookup = catalog['routine:api.transport_departures(text,text,text[],text[])']
                self.assertIn(['egi_transport_reader', 'EXECUTE', False], lookup['acl'])
                self.assertIn(['calls', 'routine:transports.exact(text,text)', 'inferred'], lookup['links'])
                self.assertIn('trigger:transports.versions.finish_required', catalog)
                fk = catalog['constraint:transports.departures.departures_version_key_pattern_fkey']
                self.assertEqual(fk['target_columns'], ['version_key', 'pattern'])
                self.assertEqual(fk['columns'], ['version_key', 'pattern'])
                self.assertEqual(fk['cardinality'], '0..many children to 1 parent')
                self.assertIn('2879', catalog['table:transports.departures']['columns'][-1]['comment'])
                self.assertNotIn(str(cluster.data).encode(), files['inventory.json'])
                self.assertEqual(run(live.read_catalogue(cluster, history), docs, False), 0)
                live.query(cluster, """
                    ALTER TABLE transports.trips ADD COLUMN example integer DEFAULT 1;
                    GRANT SELECT ON transports.versions TO egi_map_reader;
                    CREATE OR REPLACE FUNCTION transports.sorted_minutes(times integer[]) RETURNS boolean
                    LANGUAGE plpgsql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $probe$
                    BEGIN RETURN false; END $probe$;
                """)
                errors = StringIO()
                with redirect_stderr(errors):
                    self.assertEqual(run(live.read_catalogue(cluster, history), docs, False), 1)
                for change in ('table:transports.trips (columns)', 'routine:transports.sorted_minutes(integer[]) (sha256)',
                               'table:transports.versions (acl)'):
                    self.assertIn(change, errors.getvalue())
                self.assertEqual(files, {f.name: f.read_bytes() for f in (docs / 'inventory').iterdir()})
                self.check_invalid_changes(cluster, history, docs, files)
            self.assertFalse(cluster.path.exists())

    def check_invalid_changes(self, cluster, history, docs, files):
        """Verify a real rename, new types and unrelated drift in one failed review."""
        live.query(cluster, '''
            ALTER TABLE transports.trips RENAME TO new_trips;
            CREATE TYPE transports.review_state AS ENUM ('later', 'now');
            CREATE TYPE transports.review_pair AS (name text, value integer);
            CREATE DOMAIN transports.review_tags AS text[];
        ''')
        trace = (live.HERE / 'history.sql').read_text()
        for line in live.query(cluster, r'\set change 168_probe' + '\n' + trace):
            address, xid, label, name = json.loads(line)
            history.setdefault(address, [(xid, name, label)])
        for write in (False, True):
            rows, bounds = live.read_catalogue(cluster, history)
            types = {row['id']: row for row in rows if row['id'].startswith('type:transports.')}
            self.assertEqual(set(types), {'type:transports.review_state', 'type:transports.review_pair',
                                          'type:transports.review_tags'})
            self.assertEqual(types['type:transports.review_state']['labels'], ['later', 'now'])
            errors = StringIO()
            with redirect_stderr(errors):
                self.assertEqual(run((rows, bounds), docs, write), 1)
            for message in ('removed table:transports.trips', 'added table:transports.new_trips',
                            'Orphaned annotations: table:transports.trips',
                            'Missing classification: table:transports.new_trips',
                            'added type:transports.review_state', 'changed table:transports.versions (acl)'):
                self.assertIn(message, errors.getvalue())
            self.assertEqual(files, {f.name: f.read_bytes() for f in (docs / 'inventory').iterdir()})

    def test_failure_teardown(self):
        """An identity mismatch aborts before deploy and closes its private cluster."""
        binary = Path(os.environ.get('EGI_PG_BIN', '/Library/PostgreSQL/18/bin'))
        with tempfile.TemporaryDirectory() as tmp, ResourceRun(Path(tmp)).activate():
            with self.assertRaisesRegex(RuntimeError, 'identity mismatch'):
                with OwnedCluster(ROOT, binary, 65432, 'wrong_database') as cluster:
                    live.deploy(cluster)
            self.assertFalse(cluster.path.exists())
