"""Verify published site facts using one owned synthetic DB and the selected app reader."""
import json
import os
from pathlib import Path
import shutil
import sys
import tempfile
import unittest

from test_catalogue_reader_native import CatalogueReaderTests as T, PID, ITEM, literal


@unittest.skipUnless(os.getenv('EGI_PUBLISHED_SITES_NATIVE')=='1' and os.getenv('EGI_APP_SOURCE'),
                     'requires explicitly selected app and lightweight native fixture')
class PublishedSiteReadTests(unittest.TestCase):
    """Keep publication, per-binding conjunction and contact protection authoritative."""

    def test_published_site_contract_and_http(self):
        """Test released aliases, overrides, safe HTTP projection and reversibility."""
        OUT=Path(self.enterContext(tempfile.TemporaryDirectory(prefix='egi-published-sites-')))
        self.assertGreater(shutil.disk_usage(OUT).free/2**30,15)
        report={'passed':False,'resources_closed':False}
        try:
            T.setUpClass();T.file('verify/116_published_site_facts.sql')
            T.run_sql(f"""
        DO $test$ DECLARE ctx jsonb; old uuid; binding uuid:=gen_random_uuid(); first jsonb; result jsonb;
         t uuid; territory uuid; vr uuid; vocabulary uuid; ax_need uuid; ax_offer uuid; ax_access uuid; ax_audience uuid; terms jsonb:='[]'; axes jsonb;
         need uuid; offer uuid; access uuid; audience uuid; release uuid; adoption uuid; service uuid; rev uuid; body jsonb; member record; loc uuid;
        BEGIN
         ctx:=editorial.read_preparation_sites('{PID}','{ITEM}');old:=(ctx->>'item_version_id')::uuid;first:=ctx#>'{{sites,0}}';
         result:=editorial.save_preparation_sites('{PID}','{ITEM}',old,jsonb_build_array(
          jsonb_build_object('op','update','binding_id',first->'binding_id','binding_version_id',first->'binding_version_id','site_version_id',first->'site_version_id',
           'specific',jsonb_build_object('prestations','[]'::jsonb,'contacts','[]'::jsonb,'schedules','[]'::jsonb,'conditions','[]'::jsonb)),
          jsonb_build_object('op','add','binding_id',binding,'address','School published 241/g','specific',jsonb_build_object(
           'prestations',jsonb_build_array(jsonb_build_object('category','source-health','code','source-P','label','P source occurrence')),
           'conditions','[]'::jsonb,'contacts',jsonb_build_array(jsonb_build_object('owner','service','channel','phone','value','+390612340000','display','Published school phone')),'directions','School side entrance',
           'schedules',jsonb_build_array(jsonb_build_object('scope','service','text','School Monday','intervals',jsonb_build_array(jsonb_build_object('weekday',1,'start','10:00','end','12:00','overnight',false)))),
           'costs',jsonb_build_array(jsonb_build_object('scope','service','state','free','text','Free school'))))), 'Synthetic published site-specific facts',gen_random_uuid());
         t:=pg_temp.save('territory','{{"code":"b116-scope","name":"Synthetic B116 territory","timezone_name":"Europe/Rome"}}');PERFORM pg_temp.publish(t);
         SELECT entity_id INTO territory FROM governance.entity_revisions WHERE revision_id=t;
         vr:=pg_temp.save('taxonomy_vocabulary','{{"code":"b116-vocab","name":"Published vocabulary fixture"}}');PERFORM pg_temp.publish(vr);
         SELECT entity_id INTO vocabulary FROM governance.entity_revisions WHERE revision_id=vr;
         ax_need:=governance.create_taxonomy_axis(vocabulary,'need');ax_offer:=governance.create_taxonomy_axis(vocabulary,'offer');ax_access:=governance.create_taxonomy_axis(vocabulary,'access');ax_audience:=governance.create_taxonomy_axis(vocabulary,'audience');
         t:=pg_temp.save('taxonomy_term',jsonb_build_object('name','Salute','vocabulary_id',vocabulary,'axis_id',ax_need,'code','health',
          'presentation_metadata','{{"code":"salute","original_codes":["source-health"]}}'::jsonb));PERFORM pg_temp.publish(t);
         SELECT entity_id INTO need FROM governance.entity_revisions WHERE revision_id=t;terms:=terms||jsonb_build_array(jsonb_build_object('term_id',need,'revision_id',t));
         t:=pg_temp.save('taxonomy_term',jsonb_build_object('name','P approved label','vocabulary_id',vocabulary,'axis_id',ax_offer,'code','lesson',
          'presentation_metadata','{{"code":"salute:lesson","need":"salute","original_codes":["source-P"]}}'::jsonb));PERFORM pg_temp.publish(t);
         SELECT entity_id INTO offer FROM governance.entity_revisions WHERE revision_id=t;terms:=terms||jsonb_build_array(jsonb_build_object('term_id',offer,'revision_id',t));
         t:=pg_temp.save('taxonomy_term',jsonb_build_object('name','Appointment required','vocabulary_id',vocabulary,'axis_id',ax_access,'code','appointment',
          'presentation_metadata','{{"code":"appointment_required","original_codes":["appointment"]}}'::jsonb));PERFORM pg_temp.publish(t);
         SELECT entity_id INTO access FROM governance.entity_revisions WHERE revision_id=t;terms:=terms||jsonb_build_array(jsonb_build_object('term_id',access,'revision_id',t));
         t:=pg_temp.save('taxonomy_term',jsonb_build_object('name','Adults with source evidence','vocabulary_id',vocabulary,'axis_id',ax_audience,'code','adults','presentation_metadata','{{"code":"adults"}}'::jsonb));PERFORM pg_temp.publish(t);
         SELECT entity_id INTO audience FROM governance.entity_revisions WHERE revision_id=t;terms:=terms||jsonb_build_array(jsonb_build_object('term_id',audience,'revision_id',t));
         axes:=jsonb_build_array(jsonb_build_object('axis_id',ax_need,'label','Need'),jsonb_build_object('axis_id',ax_offer,'label','Offer'),jsonb_build_object('axis_id',ax_access,'label','Access'),jsonb_build_object('axis_id',ax_audience,'label','Audience'));
         release:=governance.freeze_taxonomy_release(vr,'v1',axes,terms,'[]','Release exact aliases');
         adoption:=governance.adopt_taxonomy_release(territory,release,'2026-01-01',NULL,'Synthetic mapping adoption');
         FOR member IN SELECT m.*,h.revision_id,h.version,h.draft FROM editorial.preparation_members m JOIN editorial.catalogue_heads h USING(source_key)
          WHERE m.item_id IN ('{ITEM}','99100000-0000-0000-0000-000000000002') ORDER BY m.item_id LOOP
          body:=editorial.revision_body(member.revision_id)||jsonb_build_object('territories',jsonb_build_array(territory),
           'classifications',jsonb_build_array(jsonb_build_object('adoption_id',adoption,'term_id',need),jsonb_build_object('adoption_id',adoption,'term_id',offer),jsonb_build_object('adoption_id',adoption,'term_id',access),jsonb_build_object('adoption_id',adoption,'term_id',audience)),
           'contacts',jsonb_build_array(jsonb_build_object('channel_type','phone','value','+390612340000','is_public',true)),
           'cost_state','paid','cost_note','Common cost note',
           'schedules',jsonb_build_array(jsonb_build_object('timezone','Europe/Rome','scope','service','days',jsonb_build_array(jsonb_build_object('weekday',1,'state','intervals','intervals',jsonb_build_array(jsonb_build_object('opens','08:00','closes','09:00')))))));
          rev:=governance.save_revision('service',member.canonical_service_id,member.revision_id,NULL,body,'Publish exact common facts and site overrides');
          PERFORM editorial.catalogue_record(member.source_key,member.version,rev,member.draft,gen_random_uuid(),'b116-published','{{}}');
          FOR loc IN SELECT DISTINCT location_id FROM data.service_places WHERE revision_id=rev AND location_id IS NOT NULL LOOP
           IF NOT EXISTS(SELECT FROM governance.published_heads WHERE entity_id=loc) THEN
            PERFORM pg_temp.publish((SELECT revision_id FROM governance.working_heads WHERE entity_id=loc));
           END IF;
          END LOOP;
          PERFORM pg_temp.publish(rev);
         END LOOP;
        END $test$;
        """,helpers=True,commit=True)
            token=json.loads(T.run_sql("SELECT editorial.catalogue_snapshot('published',NULL);",rr=True).stdout)
            page=json.loads(T.run_sql("SELECT editorial.catalogue_page('published',NULL,"+literal(token)+"::jsonb);",rr=True).stdout)
            assert page['result_counts']['services_total']==2 and page['result_counts']['markers']==1
            root=next(row for row in page['items'] if row['site_count']==2)
            map_rows=json.loads(T.run_sql("SELECT jsonb_agg(r) FROM editorial.catalogue_map_rows('published',NULL,"+literal(token)+"::jsonb) r;",rr=True).stdout)
            map_root=next(row for row in map_rows if row['id']==root['id'])
            assert map_root['refinement']['costs'][0]['state']=='paid'
            assert len(map_root['sites'])==2
            school=next(site for site in map_root['sites'] if site['address']=='School published 241/g')
            assert school['refinement']['costs'][0]['state']=='free'
            assert school['refinement']['schedules'][0]['intervals'][0]['start']=='10:00'
            cleared=next(site for site in map_root['sites'] if site['address']!='School published 241/g')
            assert cleared['refinement']['schedules']==[] and 'canonical_hours' not in cleared['refinement']

            detail=json.loads(T.run_sql("SELECT editorial.catalogue_detail('published',NULL,"+literal(root['id'])+","+literal(token)+"::jsonb);",rr=True).stdout)
            assert len(detail['published_site_specifics'])==2
            refs=json.loads(T.run_sql("SELECT editorial.catalogue_field_evidence('published',NULL,"+literal(root['id'])+","+literal(detail['item']['service_revision_id'])+",NULL,"+literal(token)+"::jsonb);",rr=True).stdout)
            assert {'schedules','prestations','costs','categories','conditions'} <= {r['field'] for r in refs['references']},refs
            assert len({r['id'] for r in refs['references']})==len(refs['references']),refs
            for ref in refs['references']:
                fragment=json.loads(T.run_sql("SELECT editorial.catalogue_field_evidence('published',NULL,"+literal(root['id'])+","+literal(detail['item']['service_revision_id'])+",NULL,"+literal(token)+"::jsonb,'it',"+literal(ref['id'])+");",rr=True).stdout)
                assert fragment['reference']['field']==ref['field'],fragment
            for place in root['places']:
                bound=json.loads(T.run_sql("SELECT editorial.catalogue_field_evidence('published',NULL,"+literal(root['id'])+","+literal(detail['item']['service_revision_id'])+","+literal(place['binding_id'])+","+literal(token)+"::jsonb);",rr=True).stdout)
                suppressed=set(detail['published_site_specifics'][place['binding_id']]) & {'schedules','prestations','costs','conditions'}
                assert not suppressed & {r['field'] for r in bound['references']},bound
            terms=json.loads(T.run_sql("SELECT coalesce(jsonb_agg(jsonb_build_object('term_id',term_id,'axis_code',axis_code,'presentation',presentation_metadata,'name',api.resolve_text(name_content_id,'it'))),'[]') FROM api.public_taxonomy;").stdout)
            instant=json.loads(T.run_sql("SELECT to_jsonb(statement_timestamp()::text);").stdout)
            (OUT/'B116-public-envelope.json').write_text(json.dumps({'synthetic':True,'detail':detail,'taxonomy':terms,'evaluated_at':instant},indent=2)+'\n')

            selected=json.loads(T.run_sql("SELECT editorial.catalogue_page('published',NULL,"+literal(token)+"::jsonb,"+literal({'site_filters':{'prestations':['salute:lesson'],'access':['appointment_required']}})+"::jsonb);",rr=True).stdout)
            assert selected['result_counts']['services_filtered']==1 and selected['items'][0]['id']!=root['id'],selected
            assert any(p['filter_facts']['prestations'][0]['mapping_status']=='mapped' for p in root['places'] if p['filter_facts']['prestations'])
            unmapped=json.loads(T.run_sql("SELECT editorial.catalogue_map_published_prestations('[{\"category\":\"source-health\",\"code\":\"no-alias\",\"label\":\"P approved label\"}]');").stdout)
            assert unmapped[0]['mapping_status']=='unmapped' and unmapped[0]['code'].startswith('unmapped/')
            # The published service revision is exact; later work site edits cannot enter it.
            public_before=T.run_sql('SELECT jsonb_agg(to_jsonb(h) ORDER BY entity_id) FROM governance.published_heads h;').stdout
            T.run_sql(f"""DO $test$ DECLARE ctx jsonb; target jsonb; BEGIN
              ctx:=editorial.read_preparation_sites('{PID}','{ITEM}');SELECT value INTO target FROM jsonb_array_elements(ctx->'sites') WHERE value->>'address'='School published 241/g';
              PERFORM editorial.save_preparation_sites('{PID}','{ITEM}',(ctx->>'item_version_id')::uuid,jsonb_build_array(jsonb_build_object('op','update',
               'binding_id',target->'binding_id','binding_version_id',target->'binding_version_id','site_version_id',target->'site_version_id',
               'specific',jsonb_build_object('directions','UNPUBLISHED private work note'))),'Working-only later facts',gen_random_uuid()); END $test$;""",commit=True)
            assert T.run_sql('SELECT jsonb_agg(to_jsonb(h) ORDER BY entity_id) FROM governance.published_heads h;').stdout==public_before
            current=json.loads(T.run_sql("SELECT editorial.catalogue_detail('published',NULL,"+literal(root['id'])+",editorial.catalogue_snapshot('published',NULL));",rr=True).stdout)
            assert 'UNPUBLISHED' not in json.dumps(current)
            # Exercise B101 and the actual HTTP reader over the same populated synthetic publication.
            import os
            APP=Path(os.environ['EGI_APP_SOURCE'])
            os.environ['EGI_SITES_HTTP_TEST_DSN']=' '.join(f'{"dbname" if key=="PGDATABASE" else key[2:].lower()}={value}' for key,value in T.env.items() if key in ('PGHOST','PGPORT','PGDATABASE','PGUSER'))
            sys.path[:0]=[str(APP),str(APP/'tests')]
            from test_preparation_sites_http_native import SiteHTTPTests
            transport=SiteHTTPTests('test_published_multisite_detail_reuses_safe_canonical_projection')
            try:
                transport.setUp()
                contexts=transport.client.get('/api/community/contesti');assert contexts.status_code==200,contexts.text
                public=next(row for row in contexts.json()['items'] if row['context_key']=='published')
                headers={'x-egi-local-catalogue':'published','x-egi-catalogue-snapshot':json.dumps(public)}
                response=transport.client.get('/api/community/catalogo/'+root['id'],headers=headers)
                assert response.status_code==200,response.text
                vm=response.json()['site_context'];assert vm['target_kind']=='published' and len(vm['sites'])==2
                assert all(site['effective'] for site in vm['sites']) and vm['selection_required']
                assert 'published_site_specifics' not in response.json() and 'source_key' not in json.dumps(vm)
                assert any(site['specific'].get('directions')=='School side entrance' for site in vm['sites'])
                (OUT/'B116-public-http.json').write_text(json.dumps({'passed':True,'status':response.status_code,'site_context':vm,'headers':dict(response.headers)},indent=2)+'\n')
            finally:transport.doCleanups()
            # A site-specific occurrence must obey the same current contact protections as the public card.
            T.run_sql(f"""DO $test$ DECLARE h record; previous_public uuid; body jsonb; rev uuid; BEGIN
              SELECT ch.*,m.canonical_service_id AS service_id INTO h FROM editorial.preparation_members m JOIN editorial.catalogue_heads ch USING(source_key) WHERE m.preparation_id='{PID}' AND m.item_id='{ITEM}';
              SELECT revision_id INTO previous_public FROM governance.published_heads WHERE entity_id=h.service_id;
              body:=editorial.revision_body(h.revision_id)||jsonb_build_object('contacts',jsonb_build_array(jsonb_build_object('channel_type','phone','value','+390612340000','is_public',false)));
              rev:=governance.save_revision('service',h.service_id,h.revision_id,previous_public,body,'Synthetic protection applies to site occurrence');
              PERFORM editorial.catalogue_record(h.source_key,h.version,rev,h.draft,gen_random_uuid(),'b116-contact-protection','{{}}');
              PERFORM pg_temp.publish(rev,previous_public);
            END $test$;""",helpers=True,commit=True)
            protected=json.loads(T.run_sql("SELECT editorial.catalogue_detail('published',NULL,"+literal(root['id'])+",editorial.catalogue_snapshot('published',NULL));",rr=True).stdout)
            assert '+390612340000' not in json.dumps(protected['published_site_specifics']),protected['published_site_specifics']
            assert any(value.get('contacts')==[] for value in protected['published_site_specifics'].values())
            if T.run_sql("SELECT to_regprocedure('editorial.read_sites_before_history(uuid,uuid,uuid)') IS NOT NULL;").stdout.strip()=='t':
                T.file('revert/104_preparation_history.sql')
            T.file('revert/116_published_site_facts.sql')
            T.run_sql("SELECT editorial.catalogue_page('published',NULL,editorial.catalogue_snapshot('published',NULL));",rr=True)
            T.file('deploy/116_published_site_facts.sql');T.file('verify/116_published_site_facts.sql')
            report.update(passed=True,cases=['Published common vs site overrides','Explicit released code aliases','No equivalence by label','Cross-site P/access negative','Working edits excluded','Protected contacts excluded from site facts','Real B101 HTTP published site context','Populated revert/redeploy'])
        finally:
            T.doClassCleanups();report['resources_closed']=True
            (OUT/'B116-native.json').write_text(json.dumps(report,indent=2)+'\n')
        print(json.dumps(report))
