"""Verify one multi-field submission and independent decisions on an owned PostgreSQL target."""
from concurrent.futures import ThreadPoolExecutor
import json
import os
import unittest
from uuid import uuid4
import test_catalogue_reader_native as fixtures

PID, ITEM, literal = fixtures.PID, fixtures.ITEM, fixtures.literal
INSTANCE = '95000000-0000-0000-0000-000000000020'
HASH = 'a'*64


@unittest.skipUnless(os.getenv('EGI_CONTEXTUAL_REPORTS_NATIVE') == '1', 'requires an owned native fixture')
class ContextualReportsTests(unittest.TestCase):
    """Use actual B101 scopes and native writer serialization, not mocked receipts."""

    def test_multi_field_receipts_decisions_and_retention(self):
        """Keep old reports readable, reject stale targets, conserve one row and preserve journals."""
        target = fixtures.CatalogueReaderTests
        try:
            target.setUpClass()
            self.target = target
            self.session_hash = HASH
            target.file('verify/124_contextual_map_reports.sql')
            target.file('revert/124_contextual_map_reports.sql')
            target.file('deploy/124_contextual_map_reports.sql')
            target.file('verify/124_contextual_map_reports.sql')
            target.run_sql(f"SELECT editorial.configure_local_operator('10000000-0000-0000-0000-000000000001');SELECT editorial.start_local_instance('{INSTANCE}');SELECT editorial.open_local_session('{INSTANCE}','{HASH}');", commit=True)
            # The fixture deliberately adds an explicit site override before the viewed version.
            self.call(f"""
DO $test$ DECLARE ctx jsonb;site jsonb; BEGIN
 ctx:=editorial.read_preparation_sites('{PID}','{ITEM}');site:=ctx#>'{{sites,0}}';
 PERFORM editorial.save_preparation_sites('{PID}','{ITEM}',(ctx->>'item_version_id')::uuid,
 jsonb_build_array(jsonb_build_object('op','update','binding_id',site->'binding_id','binding_version_id',site->'binding_version_id','site_version_id',site->'site_version_id','specific','{{"schedules":[]}}'::jsonb)),
 'Explicit site report target',gen_random_uuid());
END $test$;SELECT '{{}}'::jsonb;
""", writing=True, commit=True)
            before = self.counts()
            current = self.call(f"SELECT editorial.read_preparation_sites('{PID}','{ITEM}');")
            version, binding = current['item_version_id'], current['sites'][0]['binding_id']
            offered = self.call(f"SELECT editorial.map_report_targets('{PID}','{ITEM}','{version}','{binding}');")
            self.assertIn('card/provider', offered['fields'])
            self.assertFalse(offered['fields']['card/provider']['present'])
            self.assertNotIn('common/schedules', offered['fields'])
            self.assertIn('site/'+binding+'/schedules', offered['fields'])
            payload = {'kind': 'card_error', 'binding_id': binding, 'entries': [
                {'field_key': 'common/contacts', 'displayed_value': 'Contatti non indicati', 'explanation': 'The source lists a phone', 'correction': '+39061234', 'source_url': 'https://example.invalid/contact', 'source_text': 'Declared contact'},
                {'field_key': 'site/'+binding+'/schedules', 'displayed_value': 'Orari non indicati', 'explanation': '', 'correction': 'Monday 09:00–12:00'},
                {'field_key': 'card/provider', 'displayed_value': '', 'explanation': '', 'correction': 'Declared provider'}]}
            key = str(uuid4())
            with ThreadPoolExecutor(max_workers=2) as pool:
                receipts = list(pool.map(lambda _: self.submit(version, payload, key), range(2)))
            self.assertEqual(receipts[0], receipts[1])
            report = receipts[0]['report_id']
            self.assertEqual(receipts[0]['entry_count'], 3)
            self.assertEqual(self.counts(), [before[0], before[1], before[2]+1, before[3]+1])
            view = self.read(report)
            self.assertEqual(len(view['contextual']['entries']), 3)
            self.assertEqual(view['contextual']['entries'][0]['displayed_value'], 'Contatti non indicati')
            self.assertEqual(view['contextual']['entries'][0]['snapshot_value'], [])
            self.assertEqual(view['contextual']['entries'][2]['correction'], 'Declared provider')
            self.assertTrue(all(entry['current']['outcome'] == 'pending' for entry in view['contextual']['entries']))
            self.assertNotIn('private_note', json.dumps(view))
            original = json.dumps(view['contextual']['entries'][0], sort_keys=True)
            entry_key = str(uuid4())
            receipt = self.decide(report, 0, 0, 'accepted', entry_key)
            self.assertEqual(receipt['event_seq'], 1)
            self.decide(report, 1, 0, 'rejected', str(uuid4()))
            view = self.read(report)
            self.assertEqual([entry['current']['outcome'] for entry in view['contextual']['entries']], ['accepted', 'rejected', 'pending'])
            self.assertEqual(view['current']['state'], 'open', 'entry decisions do not implicitly close the report')
            self.assertNotEqual(json.dumps(view['contextual']['entries'][0], sort_keys=True), original)
            self.assertEqual(view['contextual']['entries'][0]['correction'], '+39061234')
            self.assertEqual(self.counts()[:2], before[:2], 'neither revisions nor publications change')
            changed = {**payload, 'kind': 'technical'}
            self.assert_error(self.submit(version, changed, key, ok=False), 'private_report_request_reused')
            bad = {**payload, 'entries': [{**payload['entries'][0], 'field_key': 'site/ffffffff-ffff-ffff-ffff-ffffffffffff/contacts'}]}
            self.assert_error(self.submit(version, bad, str(uuid4()), ok=False), 'report_field_not_offered')
            duplicate = {**payload, 'entries': [payload['entries'][0], payload['entries'][0]]}
            self.assert_error(self.submit(version, duplicate, str(uuid4()), ok=False), 'duplicate_report_field')
            self.assert_error(self.submit('ffffffff-ffff-ffff-ffff-ffffffffffff', payload, str(uuid4()), ok=False), 'report_viewed_version_changed')
            foreign = {**payload, 'binding_id': 'ffffffff-ffff-ffff-ffff-ffffffffffff'}
            self.assert_error(self.submit(version, foreign, str(uuid4()), ok=False), 'report_binding_not_found')
            # Transaction rollback loses both the single queue row and its bundle atomically.
            count = self.counts()
            self.submit(version, {**payload, 'kind': 'technical'}, str(uuid4()), commit=False)
            self.assertEqual(self.counts(), count)
            legacy = self.call(f"SELECT editorial.submit_private_item_report('{PID}','{ITEM}','{version}','Legacy single-field report','{uuid4()}');", writing=True, commit=True)
            self.assertIsNone(self.read(legacy['report_id'])['contextual'])
            queue = self.call(f"SELECT editorial.list_contextual_private_reports('{PID}','{ITEM}');")
            self.assertEqual(queue['total'], 2)
            self.assertEqual(sum(row['contextual'] is not None for row in queue['items']), 1)
            # Two different intents on the same entry sequence have one winner and one conflict.
            with ThreadPoolExecutor(max_workers=2) as pool:
                outcomes = list(pool.map(lambda outcome: self.decide(report, 0, 1, outcome, str(uuid4()), ok=False), ['rejected', 'needs_information']))
            self.assertEqual(sum(result.returncode == 0 for result in outcomes), 1)
            self.assertTrue(any('report_entry_event_conflict' in result.stderr for result in outcomes))
            self.assertEqual(self.decide(report, 0, 0, 'accepted', entry_key), receipt)
            history = self.call(f"SELECT editorial.list_private_report_entry_events('{PID}','{report}',0,0,1);")
            self.assertEqual(history['total'], 2)
            self.assertEqual(len(history['items']), 1)
            # A matching durable submission receipt survives an intentional later work edit.
            self.call(f"""
DO $test$ DECLARE ctx jsonb; BEGIN
 ctx:=editorial.read_preparation_sites('{PID}','{ITEM}');
 PERFORM editorial.save_preparation_sites('{PID}','{ITEM}',(ctx->>'item_version_id')::uuid,
 jsonb_build_array(jsonb_build_object('op','add','binding_id',gen_random_uuid(),'address','Later deliberate fixture site','specific','{{}}'::jsonb)),
 'Later work edit for stale-retry regression',gen_random_uuid());
END $test$;SELECT '{{}}'::jsonb;
""", writing=True, commit=True)
            self.assertEqual(self.submit(version, payload, key), receipts[0])
            self.assert_error(self.submit(version, payload, str(uuid4()), ok=False), 'report_viewed_version_changed')
            version = self.call(f"SELECT editorial.read_preparation_sites('{PID}','{ITEM}');")['item_version_id']
            # A genuine no-binding card remains reportable, including technical Map problems.
            remote = '99100000-0000-0000-0000-000000000003'
            remote_version = self.call(f"SELECT editorial.read_preparation_item('{PID}','{remote}');", item=remote)['item_version_id']
            remote_targets = self.call(f"SELECT editorial.map_report_targets('{PID}','{remote}','{remote_version}',NULL);", item=remote)
            self.assertIn('card/site', remote_targets['fields'])
            technical = {'kind':'technical','binding_id':None,'entries':[{'field_key':'item','displayed_value':'Map problem','explanation':'The map control does not work','correction':''}]}
            count = self.counts()
            temporary = self.call(f"SELECT editorial.submit_contextual_private_report('{PID}','{remote}','{remote_version}',{literal(technical)}::jsonb,'{uuid4()}');", item=remote, writing=True)
            self.assertEqual(temporary['kind'], 'technical')
            self.assertEqual(self.counts(), count)
            self.permissions(report, version, payload)
            refused = target.run_sql((fixtures.ROOT/'revert/124_contextual_map_reports.sql').read_text(), ok=False)
            self.assert_error(refused, 'contextual_reports_not_empty')
            self.assertIn('private_report_bundles', target.run_sql("SELECT to_regclass('editorial.private_report_bundles');").stdout)
        finally:
            target.doClassCleanups()

    @unittest.skipUnless(os.getenv('EGI_APP_SOURCE'), 'requires the selected app consumer checkout')
    def test_http_consumer(self):
        """Compose the real app only on this owned disposable provider fixture."""
        import sys
        from pathlib import Path
        import psycopg
        app=Path(os.environ['EGI_APP_SOURCE']).resolve()
        sys.path[:0]=[str(app),str(app/'tests')]
        from test_contextual_reports_http_native import exercise_contextual_reports
        target=fixtures.CatalogueReaderTests
        try:
            target.setUpClass()
            dsn=' '.join(f'{"dbname" if key=="PGDATABASE" else key[2:].lower()}={value}' for key,value in target.env.items() if key in ('PGHOST','PGPORT','PGDATABASE','PGUSER'))
            exercise_contextual_reports(self,lambda:psycopg.connect(dsn))
        finally:target.doClassCleanups()

    def call(self, sql, writing=False, commit=False, role=None, ok=True, item=ITEM):
        """Open a native verified B101 item transaction for exactly this operation."""
        bound = f"DO $auth$ BEGIN PERFORM editorial.verify_local_session('{INSTANCE}','{self.session_hash}','library','{PID}','{item}',{'true' if writing else 'false'}); END $auth$;"
        result = self.target.run_sql(bound+sql, commit=commit, role=role, ok=ok)
        return json.loads(result.stdout) if ok else result

    def submit(self, version, payload, key, commit=True, ok=True, role=None):
        """Submit one exact intent; concurrent calls use separate native sessions."""
        return self.call(f"SELECT editorial.submit_contextual_private_report('{PID}','{ITEM}','{version}',{literal(payload)}::jsonb,'{key}');", writing=True, commit=commit, ok=ok, role=role)

    def read(self, report):
        """Read the original coherent report with independently accumulated outcomes."""
        return self.call(f"SELECT editorial.read_contextual_private_report('{PID}','{report}');")

    def decide(self, report, entry, expected, outcome, key, ok=True):
        """Record only an attributable entry outcome, with its own sequence and receipt."""
        return self.call(f"SELECT editorial.decide_private_report_entry('{PID}','{report}',{entry},{expected},{literal(outcome)},'Synthetic moderation rationale','{key}');", writing=True, commit=True, ok=ok)

    def counts(self):
        """Exclude expected local session metadata from the no-editorial-mutation invariant."""
        return json.loads(self.target.run_sql("SELECT jsonb_build_array((SELECT count(*) FROM governance.entity_revisions),(SELECT count(*) FROM governance.publications),(SELECT count(*) FROM editorial.private_item_reports),(SELECT count(*) FROM editorial.private_report_bundles));").stdout)

    def assert_error(self, result, message):
        """Require an actual provider refusal with the fixed contract reason."""
        self.assertNotEqual(result.returncode, 0)
        self.assertIn(message, result.stderr)

    def permissions(self, report, version, payload):
        """Use a genuine read/edit operator without moderate, then revoke its authority."""
        actor = '10000000-0000-0000-0000-000000000093'
        self.call(f"SELECT editorial.set_preparation_grants('{PID}','{actor}',ARRAY['read','edit'],(editorial.preparation_descriptor('{PID}')->>'metadata_revision')::bigint,'{uuid4()}');", writing=True, commit=True)
        self.target.run_sql(f"GRANT egi_library_operator TO egi_lane_b_preview_reader;DELETE FROM editorial.local_operator;", commit=True)
        self.session_hash = 'b'*64
        self.target.run_sql(f"SELECT editorial.configure_local_operator('{actor}');SELECT editorial.start_local_instance('{INSTANCE}');SELECT editorial.open_local_session('{INSTANCE}','{self.session_hash}');", role='egi_lane_b_preview_reader', commit=True)
        try:
            result = self.call(f"SELECT editorial.decide_private_report_entry('{PID}','{report}',0,2,'accepted','Forbidden moderation','{uuid4()}');", writing=True, role='egi_lane_b_preview_reader', ok=False)
            self.assert_error(result, 'preparation_permission_denied')
            own_key = str(uuid4())
            self.submit(version, payload, own_key, role='egi_lane_b_preview_reader')
            self.target.run_sql(f"SELECT editorial.set_preparation_grants('{PID}','{actor}',ARRAY[]::text[],(editorial.preparation_descriptor('{PID}')->>'metadata_revision')::bigint,'{uuid4()}');", commit=True)
            self.assertNotEqual(self.submit(version, payload, own_key, role='egi_lane_b_preview_reader', ok=False).returncode, 0)
        finally:
            self.target.run_sql('DELETE FROM editorial.local_operator;', commit=True)
