"""Exercise archive migrations and authority on an owned synthetic PostgreSQL cluster."""
import json
import os
from pathlib import Path
import subprocess
import sys
import unittest
from uuid import uuid4

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'scripts'))
from devtools_source import source
source(ROOT)
from devchecks.resources import OwnedCluster

PG = Path(os.environ.get('EGI_PG_BIN', '/Library/PostgreSQL/18/bin'))


class ObjectArchiveTests(unittest.TestCase):
    """Use actual SQL, grants and committed synthetic writes, never retained data."""

    @classmethod
    def setUpClass(cls):
        """Deploy all plan changes into a private socket-only owned resource."""
        cls.cluster = OwnedCluster(ROOT, PG, 55271, 'egi_object_archive_test')
        cls.cluster.__enter__()
        cls.addClassCleanup(cls.cluster.__exit__, None, None, None)
        cls.env = cls.cluster.environment
        for line in (ROOT / 'sqitch.plan').read_text().splitlines():
            if line[:3].isdigit():
                cls.file('deploy/' + line.split()[0] + '.sql')
        changes=('130_object_archive','131_archive_writes','132_archive_retention','133_archive_backups')
        for change in reversed(changes):
            cls.file('revert/'+change+'.sql')
        for change in changes:
            cls.file('deploy/'+change+'.sql')
            cls.file('verify/'+change+'.sql')
        cls.sql("""CREATE ROLE archive_test LOGIN; GRANT egi_library_operator,egi_archive_writer TO archive_test;
          CREATE ROLE archive_stranger LOGIN; GRANT egi_library_operator TO archive_stranger;
          INSERT INTO governance.actors(actor_id,database_role,display_name) VALUES
          ('a0000000-0000-0000-0000-000000000001','archive_test','Archive test'),
          ('a0000000-0000-0000-0000-000000000002','archive_stranger','Stranger');
          INSERT INTO editorial.preparation_library(preparation_id,owner_actor_id,title,state,binding_kind,binding_ref)
          VALUES('b0000000-0000-0000-0000-000000000001','a0000000-0000-0000-0000-000000000001',
          'Archive test','working','cm_catalogue','synthetic-archive');""")

    @classmethod
    def sql(cls, statement, role=None, ok=True):
        """Execute on the allocated socket only, with bounded time and visible errors."""
        prefix = f'SET SESSION AUTHORIZATION {role};' if role else ''
        p = subprocess.run([PG/'psql', '-XqAt', '-v', 'ON_ERROR_STOP=1'],
                           input=prefix+statement, text=True, capture_output=True,
                           env=cls.env, timeout=30)
        if ok and p.returncode:
            raise AssertionError(p.stderr)
        return p

    @classmethod
    def file(cls, name):
        """Execute one selected migration/fixture on the owned database."""
        cls.sql((ROOT/name).read_text())

    def create(self):
        """Finalize an explicitly synthetic original and extraction."""
        body = json.dumps(dict(domain='synthetic', resource='fixture',
                               acquired_at='2026-01-01T00:00:00Z', original_expected=True,
                               method='fixture', version='1',original_sha256='a'*64,extracted_sha256='a'*64,
                               metadata={'uses_classified':True}))
        intent = self.sql(f"SELECT evidence_archive.begin_write('b0000000-0000-0000-0000-000000000001','{uuid4()}','{body}');", 'archive_test').stdout.strip()
        content = json.dumps(dict(sha256='a'*64, size=5, media_type='text/plain',
                                  region='local-test', bucket='synthetic', key='a'))
        result = self.sql(f"SELECT evidence_archive.finish_write('{intent}','{content}','{content}');", 'archive_test')
        return json.loads(result.stdout)

    def test_01_schema_and_no_direct_grants(self):
        """Structure is verified and ordinary roles cannot read content tables."""
        for name in ('130_object_archive','131_archive_writes','132_archive_retention','133_archive_backups'):
            self.file('verify/'+name+'.sql')
        denied = self.sql('SELECT * FROM evidence_archive.contents;', 'archive_test', ok=False)
        self.assertNotEqual(denied.returncode, 0)

    def test_02_distinct_events_shared_content_and_foreign_reader(self):
        """Equal content keeps distinct acquisitions; foreign readers fail closed."""
        first, second = self.create(), self.create()
        self.assertNotEqual(first['acquisition_id'], second['acquisition_id'])
        self.assertEqual(self.sql('SELECT count(*) FROM evidence_archive.contents;').stdout.strip(), '1')
        query = f"SELECT evidence_archive.read_acquisition('b0000000-0000-0000-0000-000000000001','{first['acquisition_id']}');"
        self.assertIn(first['acquisition_id'], self.sql(query, 'archive_test').stdout)
        self.assertNotEqual(self.sql(query, 'archive_stranger', ok=False).returncode, 0)

    def test_03_retention_hold_and_recent_release(self):
        """Old acquisition becomes protected by a use and by its recent release."""
        aid = self.create()['acquisition_id']
        def eligible():
            """Read the actual provider dry-run for the selected acquisition."""
            rows = json.loads(self.sql('SELECT evidence_archive.retention_plan();', 'archive_test').stdout)
            return next(row['eligible'] for row in rows if row['acquisition_id']==aid)
        self.assertTrue(eligible())
        self.sql(f"SELECT evidence_archive.use_acquisition('{aid}','hold','test');", 'archive_test')
        self.assertFalse(eligible())
        self.sql(f"SELECT evidence_archive.use_acquisition('{aid}','hold','test',true);", 'archive_test')
        self.assertFalse(eligible())

    def test_04_backup_fence_and_snapshot_required(self):
        """A committed pending set protects all content before export snapshot starts."""
        self.create()
        bid = self.sql("SELECT evidence_archive.begin_backup(now()+interval '7 days');", 'archive_test').stdout.strip()
        denied = self.sql(f"SELECT evidence_archive.backup_manifest('{bid}');", 'archive_test', ok=False)
        self.assertNotEqual(denied.returncode, 0)
        result = self.sql(f"BEGIN ISOLATION LEVEL REPEATABLE READ; SELECT evidence_archive.backup_manifest('{bid}'); ROLLBACK;", 'archive_test')
        self.assertIn('content_id', result.stdout)
        self.assertEqual(self.sql('SELECT bool_and(evidence_archive.backup_protected(content_id)) FROM evidence_archive.contents;').stdout.strip(), 't')
        plan=json.loads(self.sql('SELECT evidence_archive.retention_plan();','archive_test').stdout)
        self.assertTrue(all(not row['eligible'] and row['backup_protected'] for row in plan))

    def test_05_populated_revert_refuses(self):
        """A migration rollback cannot silently destroy registered evidence."""
        self.create()
        result = self.sql((ROOT/'revert/130_object_archive.sql').read_text(), ok=False)
        self.assertNotEqual(result.returncode, 0)
        self.assertIn('archive_populated_revert_refused', result.stderr)

    def test_06_concurrent_replay_and_digest_guard(self):
        """Two independent writers share a receipt and cannot finalize changed bytes."""
        from concurrent.futures import ThreadPoolExecutor
        body=json.dumps(dict(domain='synthetic',resource='concurrent',original_expected=True,
            method='fixture',version='1',original_sha256='a'*64,extracted_sha256='a'*64))
        request=uuid4()
        query=f"SELECT evidence_archive.begin_write('b0000000-0000-0000-0000-000000000001','{request}','{body}');"
        with ThreadPoolExecutor(2) as pool:
            results=list(pool.map(lambda _:self.sql(query,'archive_test').stdout.strip(),range(2)))
        self.assertEqual(results[0],results[1])
        content=json.dumps(dict(sha256='a'*64,size=5,media_type='text/plain',
            region='local-test',bucket='synthetic',key='a'))
        bad=content.replace('a'*64,'b'*64)
        result=self.sql(f"SELECT evidence_archive.finish_write('{results[0]}','{bad}','{content}');",'archive_test',ok=False)
        self.assertNotEqual(result.returncode,0)
        query=f"SELECT evidence_archive.finish_write('{results[0]}','{content}','{content}');"
        with ThreadPoolExecutor(2) as pool:
            receipts=list(pool.map(lambda _:self.sql(query,'archive_test').stdout.strip(),range(2)))
        self.assertEqual(receipts[0],receipts[1])

    def test_07_registry_tracks_current_capability_revocations(self):
        """A downgrade preserves read; a later regrant cancels that revocation."""
        pid='b0000000-0000-0000-0000-000000000001'
        actor='a0000000-0000-0000-0000-000000000002'
        self.sql(f"INSERT INTO editorial.preparation_library_grants(preparation_id,actor_id,capability,granted_by) VALUES('{pid}','{actor}','read','a0000000-0000-0000-0000-000000000001'),('{pid}','{actor}','edit','a0000000-0000-0000-0000-000000000001');")
        self.sql(f"BEGIN; SELECT evidence_archive.begin_registry_change('{uuid4()}'); SELECT editorial.set_preparation_grants('{pid}','{actor}',ARRAY['read'],1,'{uuid4()}'); COMMIT;",'archive_test')
        registry=json.loads(self.sql('SELECT evidence_archive.export_registry();','archive_test').stdout)
        self.assertEqual([g['capability'] for g in registry['revoked_grants']],['edit'])
        self.sql(f"INSERT INTO editorial.preparation_library_grants(preparation_id,actor_id,capability,granted_by) VALUES('{pid}','{actor}','edit','a0000000-0000-0000-0000-000000000001');")
        registry=json.loads(self.sql('SELECT evidence_archive.export_registry();','archive_test').stdout)
        self.assertEqual(registry['revoked_grants'],[])
