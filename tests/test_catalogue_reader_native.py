"""Exercise catalogue snapshots across real RC writers and RR reader sessions.

The fixture is synthetic and socket-only. No application server or external data
is required. psql is the already selected database transport for these checks.
"""
import json
import os
from pathlib import Path
import re
import select
import subprocess
import sys
import time
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'scripts'))
from devtools_source import source
source(ROOT)
from devchecks.resources import OwnedCluster

PID = '99000000-0000-0000-0000-000000000001'
OTHER = '99000000-0000-0000-0000-000000000002'
ITEM = '99100000-0000-0000-0000-000000000001'
PG = Path(os.environ.get('EGI_PG_BIN', '/Library/PostgreSQL/18/bin'))


def literal(value):
    """Quote a test value as a PostgreSQL string, never a shell expression."""
    if not isinstance(value, str):
        value = json.dumps(value)
    return "'" + value.replace("'", "''") + "'"


class CatalogueReaderTests(unittest.TestCase):
    """Verify scope, absence/error boundaries, stale reads and MVCC coherence."""

    @classmethod
    def setUpClass(cls):
        """Exercise the standalone reader before installing the optional geographic provider.

        Test 06 installs its own absent, working and failing provider variants.
        Contract 93 separately checks the complete plan with a verified session.
        """
        cls.cluster = OwnedCluster(ROOT, PG, 55129, 'egi_lane_b_preview')
        cls.cluster.__enter__()
        cls.addClassCleanup(cls.cluster.__exit__, None, None, None)
        cls.env = cls.cluster.environment
        for line in (ROOT / 'sqitch.plan').read_text().splitlines():
            if re.match(r'^\d{3}_', line):
                change = line.split()[0]
                if re.fullmatch(r'09[0-5]_geographic_.*', change):
                    continue
                cls.file('deploy/' + change + '.sql')
        cls.file('verify/110_catalogue_reads.sql')
        cls.file('tests/contract/catalogue-preview-fixture.sql')
        cls.helpers = (ROOT / 'tests/contract/fixtures.sql').read_text().split('CREATE FUNCTION pg_temp.body', 1)[1]
        cls.helpers = 'CREATE FUNCTION pg_temp.body' + cls.helpers

    @classmethod
    def run_sql(cls, sql, *, rr=False, commit=False, role=None, helpers=False, ok=True):
        """Run one bounded transaction; writes and reader isolation stay separate."""
        setup = 'BEGIN ISOLATION LEVEL REPEATABLE READ;' if rr else 'BEGIN;'
        if helpers:
            setup += cls.helpers
        if role:
            setup += 'SET LOCAL SESSION AUTHORIZATION ' + role + ';'
        result = subprocess.run([PG / 'psql', '-XqAt', '-v', 'ON_ERROR_STOP=1', '-v', 'VERBOSITY=verbose'],
                                input=setup + '\n' + sql + '\n' + ('COMMIT;' if commit else 'ROLLBACK;'),
                                env=cls.env, cwd=ROOT, text=True, capture_output=True, timeout=30)
        if ok and result.returncode:
            raise AssertionError(result.stderr)
        return result

    @classmethod
    def file(cls, path):
        """Execute a checked-in fixture or plan file on the same owned target."""
        result = subprocess.run([PG / 'psql', '-Xq', '-v', 'ON_ERROR_STOP=1', '-f', ROOT / path],
                                env=cls.env, cwd=ROOT, text=True, capture_output=True, timeout=90)
        if result.returncode:
            raise AssertionError(result.stderr)

    def snapshot(self, mode='trial', pid=PID):
        """Fetch one real token in its required verified isolation mode."""
        return json.loads(self.run_sql(f'SELECT editorial.catalogue_snapshot({literal(mode)},{literal(pid) if pid else "NULL"});', rr=True).stdout)

    def page(self, token, filters=None, skip=0, limit=50):
        """Fetch the native bounded page rather than duplicating its query."""
        pid = literal(token['preparation_id']) if token['preparation_id'] else 'NULL'
        return json.loads(self.run_sql(f'SELECT editorial.catalogue_page({literal(token["mode"])},{pid},{literal(token)}::jsonb,{literal(filters or {})}::jsonb,{skip},{limit});', rr=True).stdout)

    def assert_error(self, sql, state, message, **kwargs):
        """Assert an actual database error, including its SQLSTATE."""
        result = self.run_sql(sql, ok=False, **kwargs)
        self.assertNotEqual(result.returncode, 0)
        self.assertIn(state, result.stderr)
        self.assertIn(message, result.stderr)

    def assert_stale(self, token):
        """All secondary readers reject the same superseded snapshot."""
        pid = literal(token["preparation_id"]) if token["preparation_id"] else "NULL"
        prefix = f"{literal(token['mode'])},{pid},"
        calls = [f'catalogue_page({prefix}{literal(token)}::jsonb)',
                 f'catalogue_facets({prefix}{literal(token)}::jsonb)',
                 f'catalogue_taxonomy({prefix}{literal(token)}::jsonb)',
                 f'catalogue_detail({prefix}\'{ITEM}\',{literal(token)}::jsonb)']
        for call in calls:
            with self.subTest(call=call.split('(')[0]):
                self.assert_error('SELECT editorial.' + call + ';', '40001', 'catalogue_changed', rr=True)

    def test_01_pages_scope_counts_and_privacy(self):
        """Keep missing points visible, group shared sites and hide raw evidence."""
        token = self.snapshot()
        page = self.page(token, limit=2)
        self.assertEqual(page['result_counts'], {
            'services_total': 4, 'services_filtered': 4, 'services_with_point': 2,
            'services_without_point': 2, 'markers': 1, 'active_proposals': 2,
            'services_with_active_proposals': 1, 'ready_for_publication': None,
            'blocked_for_publication': None})
        self.assertEqual(len(page['items']), 2)
        self.assertFalse(page['coverage']['complete'])
        self.assertEqual(page['coverage']['next_offset'], 2)
        self.assertFalse(token['geography_available'])
        self.assertIsNone(page['items'][0]['geography'])
        self.assertIn(page['items'][0]['display_fields']['delivery_mode'], ('in_person','telephone'))
        self.assertNotIn('private_note', page['items'][0]['display_fields'])
        missing = self.page(token, {'has_point': False})
        self.assertEqual(len(missing['items']), 2)
        self.assertTrue(all(row['place']['geometry'] is None for row in missing['items']))
        bbox = self.page(token, {'bounds': [12, 41, 13, 42]})
        self.assertEqual(bbox['coverage']['kind'], 'viewport_page')
        self.assertEqual(len(bbox['items']), 2)
        self.assertEqual(len(self.page(token, {'proposals': True})['items']), 1)
        details = self.run_sql(f"SELECT editorial.catalogue_detail('trial','{PID}','{ITEM}',{literal(token)}::jsonb);", rr=True).stdout
        self.assertNotIn('private_note', details)
        self.assertNotIn('never-in-map-detail', details)
        self.assertIn('Owned field 1', details)
        self.assert_error(f"SELECT editorial.catalogue_detail('trial','{PID}','99100000-0000-0000-0000-000000000005',{literal(token)}::jsonb);", 'P0002', 'catalogue_entry_not_found', rr=True)
        self.assert_error(f"SELECT editorial.catalogue_page('trial','{PID}',{literal(token)}::jsonb,'{{}}',0,201);", '22023', 'invalid_catalogue_page', rr=True)
        self.assert_error(f"SELECT editorial.catalogue_snapshot('trial','99000000-0000-0000-0000-000000000003');", '55000', 'catalogue_library_only', rr=True)

    def test_02_permissions_are_rechecked(self):
        """A named read grant is neither an operator grant nor another scope."""
        self.run_sql(f"SELECT editorial.catalogue_snapshot('trial','{PID}');", rr=True, role='egi_lane_b_preview_reader')
        self.assert_error(f"SELECT editorial.catalogue_snapshot('trial','{OTHER}');", 'P0002', 'preparation_not_found', rr=True, role='egi_lane_b_preview_reader')
        self.assert_error("SELECT * FROM editorial.catalogue_read_revisions;", '42501', 'permission denied', rr=True, role='egi_lane_b_preview_reader')
        self.assert_error(f"SELECT * FROM editorial.catalogue_rows('trial','{PID}');", '42501', 'permission denied', rr=True, role='egi_lane_b_preview_reader')
        token = self.snapshot()
        for caps in ([], ['read']):
            revision = self.snapshot()['preparation_revision']
            array = "ARRAY['read']::text[]" if caps else 'ARRAY[]::text[]'
            self.run_sql(f"SELECT editorial.set_preparation_grants('{PID}','10000000-0000-0000-0000-000000000093',{array},{revision},gen_random_uuid());", commit=True)
            if not caps:
                self.assert_error(f"SELECT editorial.catalogue_page('trial','{PID}',{literal(token)}::jsonb);", 'P0002', 'preparation_not_found', rr=True, role='egi_lane_b_preview_reader')


    def test_03_revision_rollback_vocabulary_and_stale_secondaries(self):
        """Rollback preserves the token; committed data and vocabulary invalidate it."""
        old = self.snapshot()
        update = "UPDATE editorial.catalogue_cards SET summary=summary||'{\"name\":\"A committed change\"}' WHERE source_key='preview-placed';"
        self.run_sql(update)
        self.assertEqual(old, self.snapshot())
        self.run_sql(update, commit=True)
        self.assert_stale(old)
        old = self.snapshot()
        self.run_sql("UPDATE editorial.catalogue_archives SET payload=payload||'{\"concepts\":[{\"code\":\"new\"}]}' WHERE archive='metadata';", commit=True)
        self.assert_stale(old)

    def test_04_repeatable_read_spans_concurrent_commit(self):
        """A held reader stays coherent while a new transaction sees invalidation."""
        old = self.snapshot()
        with subprocess.Popen([PG / 'psql', '-XqAt', '-v', 'ON_ERROR_STOP=1'], env=self.env,
                              stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.PIPE) as reader:
            reader.stdin.write(f"BEGIN ISOLATION LEVEL REPEATABLE READ; SELECT editorial.catalogue_snapshot('trial','{PID}');\n\\echo SNAPSHOT\n".encode())
            reader.stdin.flush()
            output = b''
            deadline = time.monotonic() + 10
            while b'SNAPSHOT\n' not in output and time.monotonic() < deadline:
                if select.select([reader.stdout], [], [], 0.1)[0]:
                    output += os.read(reader.stdout.fileno(), 65536)
            if b'SNAPSHOT\n' not in output:
                reader.kill()
                self.fail('reader did not establish its snapshot')
            self.run_sql("UPDATE editorial.catalogue_cards SET summary=summary||'{\"name\":\"Concurrent name\"}' WHERE source_key='preview-placed';", commit=True)
            reader.stdin.write(f"SELECT editorial.catalogue_page('trial','{PID}',{literal(old)}::jsonb); ROLLBACK;\n".encode())
            reader.stdin.flush()
            tail, errors = reader.communicate(timeout=10)
            self.assertEqual(reader.returncode, 0, errors.decode())
            self.assertNotIn('Concurrent name', tail.decode())
            self.assertEqual(json.loads(tail)['catalogue_revision'], old['catalogue_revision'])
        self.assert_stale(old)

    def test_05_published_heads_and_documented_remote_exception(self):
        """Only actual published baselines are read; current drafts stay private."""
        empty = self.snapshot('published', None)
        self.assertEqual(self.page(empty)['items'], [])
        self.run_sql("SELECT pg_temp.publish(revision_id) FROM governance.working_heads JOIN data.location_revisions USING(revision_id); SELECT pg_temp.publish(revision_id) FROM governance.working_heads JOIN data.service_revisions USING(revision_id) WHERE data.service_revisions.entity_id IN(SELECT service_id FROM editorial.catalogue_cards WHERE source_key IN('preview-placed','preview-shared','preview-remote'));", helpers=True, commit=True)
        published = self.snapshot('published', None)
        page = self.page(published)
        taxonomy = json.loads(self.run_sql(f"SELECT editorial.catalogue_taxonomy('published',NULL,{literal(published)}::jsonb);", rr=True).stdout)
        self.assertIsInstance(taxonomy['vocabulary']['categories'], list)
        self.assertEqual(len(page['items']), 3)
        self.assertEqual(page['result_counts']['services_without_point'], 1)
        self.assertTrue(all(row['name'].startswith('Published baseline') for row in page['items']))
        self.assertFalse(published['geography_available'])
        before = page['items']
        self.run_sql("UPDATE editorial.catalogue_cards SET summary=summary||'{\"name\":\"Private source change\"}' WHERE source_key='preview-shared';", commit=True)
        self.assertEqual(self.page(self.snapshot('published', None))['items'], before)

    def test_05b_shared_location_and_private_work_versions(self):
        """Working shared points and derived edits cannot rewrite public snapshots."""
        public_before = self.page(self.snapshot('published', None))['items']
        old = self.snapshot()
        self.run_sql("SELECT pg_temp.save('location','{\"location_kind\":\"address\",\"latitude\":42.1,\"longitude\":12.8,\"coordinate_state\":\"known\",\"addresses\":[{\"formatted\":\"Via corretta\"}]}',h.entity_id,h.revision_id,(SELECT p.revision_id FROM governance.published_heads p WHERE p.entity_id=h.entity_id)) FROM governance.working_heads h JOIN data.location_revisions USING(revision_id);", helpers=True, commit=True)
        self.assert_stale(old)
        point_rows = self.page(self.snapshot(), {'has_point': True})['items']
        self.assertTrue(all(row['place']['geometry']['coordinates'] == [12.8, 42.1] for row in point_rows))
        self.assertEqual(self.page(self.snapshot('published', None))['items'], public_before)
        parents = [{'preparation_id': PID, 'expected_metadata_revision': self.snapshot()['preparation_revision']},
                   {'preparation_id': OTHER, 'expected_metadata_revision': 2}]
        attempt = json.loads(self.run_sql(f"SELECT editorial.prepare_preparation_union({literal(parents)}::jsonb,'Private preview',gen_random_uuid());", commit=True).stdout)
        self.run_sql(f"SELECT editorial.confirm_preparation_union('{attempt['attempt_id']}',{literal(attempt['digest'])},gen_random_uuid());", commit=True)
        child = attempt['preparation_id']
        context = self.snapshot('trial', child)
        rows = self.page(context)['items']
        self.assertEqual(len(rows), 5)
        self.assertTrue(all(row['item_id'] != ITEM for row in rows))
        own = rows[0]
        self.run_sql(f"SELECT editorial.save_preparation_work('{child}','{own['item_id']}','{own['item_version_id']}','{{\"name\":\"Private child edit\"}}','Da verificare','Explicit test edit',gen_random_uuid());", commit=True)
        self.assert_error(f"SELECT editorial.catalogue_page('trial','{child}',{literal(context)}::jsonb);", '40001', 'catalogue_changed', rr=True)
        changed = self.page(self.snapshot('trial', child))['items']
        self.assertIn('Private child edit', [row['name'] for row in changed])
        self.assertNotIn('Private child edit', [row['name'] for row in self.page(self.snapshot())['items']])
        self.assertEqual(self.page(self.snapshot('published', None))['items'], public_before)

    def test_06_provider_absent_failure_and_missing_point_are_distinct(self):
        """A seam stub tests failure semantics, without claiming real A integration."""
        old = self.snapshot()
        self.run_sql("CREATE FUNCTION editorial.geographic_catalogue_revision() RETURNS text LANGUAGE sql STABLE AS $$SELECT 'stub-1'::text$$; CREATE FUNCTION editorial.read_item_geography(uuid,uuid) RETURNS jsonb LANGUAGE sql STABLE AS $$SELECT '{\"geography\":{\"state\":\"missing\",\"valid\":false,\"latitude\":null,\"longitude\":null,\"decision_id\":\"private\",\"actor_id\":\"private\",\"proof\":{}}}'::jsonb$$;", commit=True)
        try:
            current = self.snapshot()
            self.assertTrue(current['geography_available'])
            self.assert_stale(old)
            row = self.page(current)['items'][0]
            self.assertEqual(row['geography']['state'], 'missing')
            self.assertFalse(row['geography']['valid'])
            self.assertNotIn('decision_id', row['geography'])
            self.assertNotIn('proof', row['geography'])
            self.run_sql("CREATE OR REPLACE FUNCTION editorial.geographic_catalogue_revision() RETURNS text LANGUAGE plpgsql STABLE AS $$BEGIN RAISE EXCEPTION 'stub_provider_failed'; END$$;", commit=True)
            self.assert_error(f"SELECT editorial.catalogue_snapshot('trial','{PID}');", 'P0001', 'stub_provider_failed', rr=True)
        finally:
            self.run_sql('DROP FUNCTION editorial.geographic_catalogue_revision(); DROP FUNCTION editorial.read_item_geography(uuid,uuid);', commit=True)

    def test_07_redeployment_does_not_reuse_revision(self):
        """A fresh revision epoch prevents ABA after a supported B110 reversion."""
        old = self.snapshot()
        if (ROOT / 'revert/112_catalogue_display_fields.sql').exists():
            self.file('revert/112_catalogue_display_fields.sql')
        if (ROOT / 'revert/111_publication_contributors.sql').exists():
            self.file('revert/111_publication_contributors.sql')
        self.file('revert/110_catalogue_reads.sql')
        self.file('deploy/110_catalogue_reads.sql')
        self.file('verify/110_catalogue_reads.sql')
        if (ROOT / 'deploy/111_publication_contributors.sql').exists():
            self.file('deploy/111_publication_contributors.sql')
            self.file('verify/111_publication_contributors.sql')
        if (ROOT / 'deploy/112_catalogue_display_fields.sql').exists():
            self.file('deploy/112_catalogue_display_fields.sql')
            self.file('verify/112_catalogue_display_fields.sql')
        self.assert_stale(old)

    def test_08_public_contributor_scope_and_stale_reads(self):
        """Existing publication proof enables the permanent filter without publishing."""
        old = self.snapshot('published', PID)
        public_before = self.page(self.snapshot('published', None))['items']
        self.assertEqual(self.page(old)['items'], [])
        write = f"SELECT editorial.record_publication_contributor('{PID}','{ITEM}',h.revision_id,h.publication_id,NULL,'99200000-0000-0000-0000-000000000001') FROM governance.published_heads h JOIN editorial.catalogue_cards c ON c.service_id=h.entity_id WHERE c.source_key='preview-placed';"
        result = self.run_sql(write, commit=True).stdout
        current = self.snapshot('published', PID)
        self.assert_stale(old)
        self.assertEqual(len(self.page(current)['items']), 1)
        self.assertEqual(self.run_sql(write, commit=True).stdout, result)
        self.assertEqual(self.snapshot('published', PID), current)
        self.assertEqual(self.page(self.snapshot('published', None))['items'], public_before)
        service = self.page(current)['items'][0]['service_id']
        rows = json.loads(self.run_sql(f"SELECT editorial.catalogue_contributors('{PID}','{service}',{literal(current)}::jsonb);", rr=True).stdout)
        self.assertEqual(rows['coverage']['total'], 1)
        self.assertNotIn('assertion_id', rows['contributors'][0])
        self.assertNotIn('original_digest', rows['contributors'][0])
        self.assert_error(f"SELECT editorial.catalogue_snapshot('published','{OTHER}');", 'P0002', 'preparation_not_found', rr=True, role='egi_lane_b_preview_reader')
        result = subprocess.run([PG / 'psql', '-Xq', '-v', 'ON_ERROR_STOP=1', '-f', ROOT / 'revert/111_publication_contributors.sql'], env=self.env, cwd=ROOT, text=True, capture_output=True, timeout=30)
        self.assertNotEqual(result.returncode, 0)
        self.assertIn('publication_lineage_not_empty', result.stderr)
        self.assertEqual(self.snapshot('published', PID), current)


if __name__ == '__main__':
    unittest.main()
