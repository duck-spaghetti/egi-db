"""Verify typed Map refinement facts on the existing owned catalogue seam."""
import json
import os
import unittest
import test_catalogue_reader_native as fixtures

PID = fixtures.PID
ITEM = fixtures.ITEM


@unittest.skipUnless(os.getenv('EGI_MAP_REFINEMENT_NATIVE') == '1', 'requires an explicitly owned native fixture')
class MapRefinementTests(unittest.TestCase):
    """Keep exact binding facts, snapshot invalidation and published isolation intact."""

    def test_refinement_contract_and_lifecycle(self):
        """Read real provider rows, explicit empties and reversible schema lifecycle."""
        target = fixtures.CatalogueReaderTests
        try:
            target.setUpClass()
            target.file('verify/122_map_refinement_facts.sql')
            target.run_sql("""
CREATE FUNCTION editorial.geographic_site_projection(uuid,uuid,uuid,uuid,uuid,jsonb) RETURNS jsonb
LANGUAGE sql STABLE AS $$ SELECT $6||'{"state":"to_verify","valid":false}'::jsonb $$;
REVOKE ALL ON FUNCTION editorial.geographic_site_projection(uuid,uuid,uuid,uuid,uuid,jsonb) FROM PUBLIC;
""", commit=True)
            before = target.run_sql(f"SELECT editorial.catalogue_snapshot('trial','{PID}');", rr=True).stdout
            initial = self.rows(target)
            self.assertEqual(len(initial), 4)
            self.assertTrue(all('refinement' in row for row in initial))
            target.run_sql(f"""
DO $test$ DECLARE ctx jsonb; chosen jsonb; BEGIN
 ctx:=editorial.read_preparation_sites('{PID}','{ITEM}');chosen:=ctx#>'{{sites,0}}';
 PERFORM editorial.save_preparation_sites('{PID}','{ITEM}',(ctx->>'item_version_id')::uuid,
 jsonb_build_array(jsonb_build_object('op','update','binding_id',chosen->'binding_id','binding_version_id',chosen->'binding_version_id','site_version_id',chosen->'site_version_id',
 'specific','{{"conditions":[{{"type":"audience","text":"Adulti","scope":"service"}}],"costs":[{{"state":"free","scope":"service"}}],"schedules":[{{"scope":"service","intervals":[{{"weekday":1,"start":"09:00","end":"12:00"}}]}}]}}'::jsonb),
 jsonb_build_object('op','add','binding_id',gen_random_uuid(),'address','Empty override site','specific','{{"conditions":[],"costs":[],"schedules":[]}}'::jsonb)),
 'Explicit typed refinement fixture',gen_random_uuid());
END $test$;
""", commit=True)
            changed = self.rows(target)
            card = next(row for row in changed if row['id'] == ITEM)
            self.assertEqual(len(card['sites']), 2)
            populated = next(site for site in card['sites'] if site['address'] != 'Empty override site')['refinement']
            empty = next(site for site in card['sites'] if site['address'] == 'Empty override site')['refinement']
            self.assertEqual(populated['conditions'][0]['text'], 'Adulti')
            self.assertEqual(populated['costs'][0]['state'], 'free')
            self.assertEqual(populated['schedules'][0]['intervals'][0]['start'], '09:00')
            self.assertEqual(empty, {'conditions': [], 'costs': [], 'schedules': []})
            stale = target.run_sql(f"SELECT editorial.catalogue_map_rows('trial','{PID}','{before.strip()}'::jsonb);", rr=True, ok=False)
            self.assertIn('catalogue_changed', stale.stderr)
            denied = target.run_sql("SELECT editorial.catalogue_map_refinement('{}');", role='egi_writer', ok=False)
            self.assertIn('permission denied', denied.stderr)
            self.assertEqual(self.rows(target, 'published'), [], 'unpublished fixtures do not enter the published stream')
            target.file('revert/122_map_refinement_facts.sql')
            target.file('deploy/122_map_refinement_facts.sql')
            target.file('verify/122_map_refinement_facts.sql')
            self.assertEqual(self.rows(target), changed)
        finally:
            target.doClassCleanups()

    @staticmethod
    def rows(target, mode='trial'):
        """Read a coherent real Map stream without client-side detail requests."""
        pid = "'" + PID + "'" if mode == 'trial' else 'NULL'
        result = target.run_sql(f"SELECT coalesce(jsonb_agg(r),'[]') FROM editorial.catalogue_map_rows('{mode}',{pid},editorial.catalogue_snapshot('{mode}',{pid})) r;", rr=True)
        return json.loads(result.stdout)
