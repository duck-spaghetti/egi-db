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
 'specific','{{"contacts":[{{"channel":"phone","value":"+3906123","purpose":"Informazioni","owner":"Segreteria"}},{{"channel":"phone","value":"+3906123","purpose":"Prenotazioni","owner":"Sportello"}}],"conditions":[{{"type":"audience","text":"Adulti","scope":"service"}}],"costs":[{{"state":"free","scope":"service"}}],"schedules":[{{"scope":"service","intervals":[{{"weekday":1,"start":"09:00","end":"12:00"}}]}}]}}'::jsonb),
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
            if os.getenv('EGI_APP_SOURCE'):
                self.http_projection(target)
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

    def http_projection(self, target):
        """Consume actual provider rows through protected app HTTP and projection jobs."""
        import sys
        from pathlib import Path
        app = Path(os.environ['EGI_APP_SOURCE'])
        sys.path[:0] = [str(app), str(app/'tests')]
        import psycopg
        from test_map_projection_http_native import MapProjectionHTTPTests
        dsn = ' '.join(f'{"dbname" if key=="PGDATABASE" else key[2:].lower()}={value}' for key, value in target.env.items() if key in ('PGHOST', 'PGPORT', 'PGDATABASE', 'PGUSER'))
        with psycopg.connect(dsn) as db:
            name, tcp = db.execute('SELECT current_database(),inet_server_addr()').fetchone()
            self.assertTrue(name.startswith('egi_lane_b_preview'))
            self.assertIsNone(tcp)
        transport = MapProjectionHTTPTests('test_build_reuse_blocks_two_tabs_and_no_editorial_writes')
        try:
            transport.app, transport.sessions, transport.client = transport.application('10000000-0000-0000-0000-000000000001', lambda: psycopg.connect(dsn))
            context = transport.client.get('/bootstrap').json()
            transport.headers = {'origin': 'http://testserver', 'x-egi-local-token': context['token'], 'x-egi-local-catalogue': 'trial/'+PID, 'x-egi-catalogue-snapshot': json.dumps(context['snapshot'])}
            transport.base = '/api/community/map-projections'
            job = transport.prepared()
            transport.ready(job)
            response = transport.client.get(transport.base+'/'+job['job_id']+'/chunks?limit=200', headers=transport.headers)
            self.assertEqual(response.status_code, 200, response.text)
            items = response.json()['items']
            places = [place for row in items for place in row.get('sites', [])]
            self.assertTrue(any(place.get('refinement', {}).get('costs', [{}])[0].get('state') == 'free' for place in places if place.get('refinement', {}).get('costs')))
            self.assertTrue(any(place.get('refinement') == {'conditions': [], 'costs': [], 'schedules': []} for place in places))
            self.assertNotIn('source_key', json.dumps(items))
            for endpoint in ['/api/community/catalogo?limit=200']:
                ordinary = transport.client.get(endpoint, headers=transport.headers)
                self.assertEqual(ordinary.status_code, 200, ordinary.text)
                self.assertEqual([row['id'] for row in ordinary.json()['items']], [row['id'] for row in items])
            detail = transport.client.get('/api/community/catalogo/'+ITEM, headers=transport.headers)
            self.assertEqual(detail.status_code, 200, detail.text)
            effective = [site['effective'] for site in detail.json()['site_context']['sites']]
            self.assertTrue(any([contact.get('purpose') for contact in facts['contacts']] == ['Informazioni', 'Prenotazioni'] for facts in effective))
            if os.getenv('EGI_MAP_REFINEMENT_EVIDENCE'):
                Path(os.environ['EGI_MAP_REFINEMENT_EVIDENCE']).write_text(json.dumps({'actual_sql_rows': len(items), 'payload_bytes': len(response.content), 'http_status': response.status_code, 'populated_and_empty_binding': True, 'contact_purposes_retained': True}, indent=2)+'\n')
            transition = {'target_context_key': 'trial/'+PID, 'state': {'filters': {'refinement': {'costs': ['free']}}}}
            reply = transport.client.post('/api/community/contesti/transizione', json=transition, headers=transport.headers)
            self.assertEqual(reply.status_code, 200, reply.text)
            self.assertEqual(reply.json()['state'], transition['state'])
        finally:
            transport.doCleanups()
