"""Exercise scoped Map citations on an owned PostgreSQL fixture, never a retained target."""
import json
import os
import unittest
import test_catalogue_reader_native as fixtures

PID = fixtures.PID
ITEM = '99100000-0000-0000-0000-000000000020'
literal = fixtures.literal


@unittest.skipUnless(os.getenv('EGI_MAP_FIELD_EVIDENCE_NATIVE') == '1', 'requires an owned native fixture')
class MapFieldEvidenceTests(unittest.TestCase):
    """Keep compact references separate from exact authorized fragments and raw dossiers."""

    def test_scoped_references_and_lifecycle(self):
        """Native reads enforce version, binding, ACL, explicit overrides and reversible SQL."""
        target = fixtures.CatalogueReaderTests
        try:
            target.setUpClass()
            target.file('verify/123_map_field_evidence.sql')
            target.run_sql(f"""
DO $test$ DECLARE rev uuid; service uuid; BEGIN
 INSERT INTO editorial.catalogue_archives(archive,digest,payload) VALUES('foreign-evidence-only','fixture','{{"evidence_sources":{{"foreign-key":{{"name":"Foreign private archive","url":"https://private.invalid/foreign"}}}}}}');
 rev:=pg_temp.save('service','{{"name":"Citation fixture","delivery_mode":"telephone","operational_status":"active"}}');
 SELECT entity_id INTO service FROM data.service_revisions WHERE revision_id=rev;
 INSERT INTO editorial.catalogue_cards VALUES('field-evidence-fixture',service,'57000000-0000-0000-0000-000000000001','working',
 '{{"id":"field-evidence-fixture","name":"Citation fixture","r2_detail":{{"description":"Original description","description_evidence":[{{"source":"Original","text":"Literal source fragment"}},{{"source":"Unknown source","text":"Unassociated private text"}},{{"source_id":"foreign-key","text":"Foreign unowned quotation"}}],"variants":[{{"field":"/service/description","values":["Alternative literal"],"evidence":[{{"source":"Original","text":"Alternative source quotation"}}]}}],"sources":[{{"name":"Original","url":"https://example.invalid/retained"}}],"contacts":[{{"channel":"phone","value":"+39061234","evidence":[{{"source":"Original","text":"Telephone quotation"}}]}}],"schedules":[],"prestations":[],"conditions":[],"costs":[]}},"private_note":"never disclose dossier"}}',
 '{{"name":"Citation fixture","address":"","status":"active","contract":{{}}}}');
 INSERT INTO editorial.catalogue_versions VALUES('field-evidence-fixture',0,rev,'{{"provenance_links":[{{"active":true,"integrity":"verified","assertion":{{"field":"description","value":"Original description","supports":[{{"source":"Original","text":"Interpreted source quotation"}}]}}}}]}}',gen_random_uuid(),'fixture',DEFAULT);
 PERFORM editorial.register_preparation_member('{PID}','{ITEM}','field-evidence-fixture',(editorial.preparation_descriptor('{PID}')->>'metadata_revision')::bigint,gen_random_uuid());
END $test$;
""", helpers=True, commit=True)
            snapshot = self.snapshot(target)
            detail = json.loads(target.run_sql(f"SELECT editorial.catalogue_detail('trial','{PID}','{ITEM}',{literal(snapshot)}::jsonb);", rr=True).stdout)
            version = detail['item']['item_version_id']
            compact = self.read(target, snapshot, version)
            refs = compact['references']
            self.assertEqual(len(refs), 4)
            self.assertEqual(len({ref['source_id'] for ref in refs}), 1)
            self.assertEqual({ref['field'] for ref in refs}, {'description', 'contacts'})
            self.assertEqual({ref['kind'] for ref in refs}, {'assertion', 'interpretation', 'alternative'})
            self.assertNotIn('Unassociated private text', json.dumps(refs))
            self.assertTrue(all('quote' not in ref for ref in refs))
            self.assertNotIn('never disclose dossier', json.dumps(compact))
            self.assertNotIn('Foreign',json.dumps(compact))
            self.assertNotIn('private.invalid',json.dumps(compact))
            description = next(ref for ref in refs if ref['field'] == 'description' and ref['kind'] == 'assertion')
            fragment = self.read(target, snapshot, version, reference=description['id'])
            self.assertEqual(fragment['reference']['quote'], 'Literal source fragment')
            self.assertEqual(fragment['reference']['kind'], 'assertion')
            self.assertEqual(fragment['reference']['availability'], 'available')
            missing = self.read(target, snapshot, version, reference='0'*64, ok=False)
            self.assertIn('field_evidence_not_found', missing.stderr)
            foreign = self.read(target, snapshot, version, binding='ffffffff-ffff-ffff-ffff-ffffffffffff', ok=False)
            self.assertIn('evidence_binding_not_found', foreign.stderr)
            stale = self.read(target, snapshot, 'ffffffff-ffff-ffff-ffff-ffffffffffff', ok=False)
            self.assertIn('catalogue_changed', stale.stderr)
            direct = target.run_sql("SELECT editorial.map_original_supports('{}','[]','contacts');", role='egi_lane_b_preview_reader', ok=False)
            self.assertIn('permission denied', direct.stderr)
            # A new binding's explicit empty contacts cannot inherit another scope's proof.
            target.run_sql(f"""
DO $test$ DECLARE ctx jsonb; BEGIN
 ctx:=editorial.read_preparation_sites('{PID}','{ITEM}');
 PERFORM editorial.save_preparation_sites('{PID}','{ITEM}',(ctx->>'item_version_id')::uuid,
 jsonb_build_array(jsonb_build_object('op','add','binding_id',gen_random_uuid(),'address','Empty citation override','specific','{{"contacts":[]}}'::jsonb)),
 'Explicit empty citation override',gen_random_uuid());
END $test$;
""", commit=True)
            changed = self.snapshot(target)
            detail = json.loads(target.run_sql(f"SELECT editorial.catalogue_detail('trial','{PID}','{ITEM}',{literal(changed)}::jsonb);", rr=True).stdout)
            changed_version = detail['item']['item_version_id']
            bound = detail['item']['places'][0]['binding_id']
            self.assertEqual({ref['field'] for ref in self.read(target, changed, changed_version, bound)['references']}, {'description'})
            self.assertIn('catalogue_changed', self.read(target, snapshot, version, ok=False).stderr)
            snapshot, version = changed, changed_version
            # Current read-only grant remains sufficient; a revoked grant invalidates replay too.
            self.assertEqual(len(self.read(target, snapshot, version, role='egi_lane_b_preview_reader')['references']), 4)
            target.run_sql(f"SELECT editorial.set_preparation_grants('{PID}','10000000-0000-0000-0000-000000000093',ARRAY[]::text[],{snapshot['preparation_revision']},gen_random_uuid());", commit=True)
            denied = self.read(target, snapshot, version, role='egi_lane_b_preview_reader', ok=False)
            self.assertNotEqual(denied.returncode, 0)
            # Actual publication uses its own snapshot and never discloses raw assertions.
            published = json.loads(target.run_sql("""
DO $test$ DECLARE rev uuid; organization uuid; BEGIN
 rev:=pg_temp.save('organization','{"name":"Published cited provider"}');PERFORM pg_temp.publish(rev);
 SELECT entity_id INTO organization FROM governance.entity_revisions WHERE revision_id=rev;
 rev:=pg_temp.save('service','{"name":"Published citation fixture","description":"Published source-backed description","delivery_mode":"telephone","operational_status":"active","contacts":[{"channel_type":"phone","value":"+39061234","is_public":true}]}'::jsonb||jsonb_build_object('organizations',jsonb_build_array(jsonb_build_object('organization_id',organization,'role_code','provider'))));
 PERFORM pg_temp.publish(rev);
END $test$;
SELECT jsonb_build_object('service',s.entity_id,'version',s.revision_id) FROM governance.published_heads h
 JOIN data.service_revisions s USING(revision_id) JOIN i18n.content_units n ON n.content_id=s.name_content_id
 WHERE n.original_text='Published citation fixture';
""", helpers=True, commit=True).stdout)
            public = json.loads(target.run_sql("SELECT editorial.catalogue_snapshot('published',NULL);", rr=True).stdout)
            service, published_version = published['service'], published['version']
            citations = json.loads(target.run_sql(f"SELECT editorial.catalogue_field_evidence('published',NULL,{literal(service)},{literal(published_version)},NULL,{literal(public)}::jsonb);", rr=True).stdout)
            self.assertTrue(citations['references'])
            self.assertIn('organizations',{ref['field'] for ref in citations['references']})
            self.assertTrue(all('quote' not in row for row in citations['references']))
            self.assertNotIn('Literal source fragment', json.dumps(citations))
            if os.getenv('EGI_APP_SOURCE'):
                self.http_boundary(target)
            target.file('revert/123_map_field_evidence.sql')
            target.file('deploy/123_map_field_evidence.sql')
            target.file('verify/123_map_field_evidence.sql')
        finally:
            target.doClassCleanups()

    @staticmethod
    def snapshot(target):
        """Use the production RR snapshot rather than construct its expected tokens."""
        return json.loads(target.run_sql(f"SELECT editorial.catalogue_snapshot('trial','{PID}');", rr=True).stdout)

    @staticmethod
    def read(target, snapshot, version, binding=None, reference=None, role=None, ok=True):
        """Read compact data or one exact fragment through the same provider fence."""
        nullable = lambda value: literal(value) if value is not None else 'NULL'
        result = target.run_sql(f"SELECT editorial.catalogue_field_evidence('trial','{PID}','{ITEM}',{literal(version)},{nullable(binding)},{literal(snapshot)}::jsonb,'it',{nullable(reference)});", rr=True, role=role, ok=ok)
        return json.loads(result.stdout) if ok else result

    def http_boundary(self, target):
        """Run the owning consumer's actual B101/HTTP assertions on this isolated target."""
        import sys
        from pathlib import Path
        app = Path(os.environ['EGI_APP_SOURCE']).resolve()
        sys.path[:0] = [str(app), str(app/'tests')]
        import psycopg
        from test_map_field_evidence_http_native import exercise_field_evidence
        dsn = ' '.join(f'{"dbname" if key=="PGDATABASE" else key[2:].lower()}={value}' for key, value in target.env.items() if key in ('PGHOST', 'PGPORT', 'PGDATABASE', 'PGUSER'))
        exercise_field_evidence(self, lambda: psycopg.connect(dsn))
        if os.getenv('EGI_MAP_REPORT_BROWSER') == '1':
            from contextual_browser_native import exercise_contextual_browser
            exercise_contextual_browser(self, lambda: psycopg.connect(dsn))
