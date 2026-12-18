"""Verify private site-aware reads on a lightweight owned native cluster.

This covers catalogue rows/markers and the real cross-site conjunction negative;
taxonomy mappings, HTTP/browser composition and capacity remain separate checks.
"""
import os
import json
from pathlib import Path
import shutil
import unittest

import test_catalogue_reader_native as fixtures
from test_catalogue_reader_native import PID, ITEM, literal


@unittest.skipUnless(os.getenv('EGI_CATALOGUE_SITES_NATIVE')=='1','requires explicit owned site-read native run')
class CatalogueSiteReadTests(unittest.TestCase):
    """Keep logical services unique while binding-specific criteria remain conjunctive."""

    def test_sites_public_detail_and_lifecycle(self):
        """Exercise sites, shared markers, published multi-place detail and reversibility."""
        self.assertGreater(shutil.disk_usage(Path(__file__)).free/2**30,15)
        T=fixtures.CatalogueReaderTests
        report={}
        try:
            T.setUpClass();T.file('verify/113_catalogue_site_reads.sql')
            value=json.loads(T.run_sql(f"SELECT editorial.catalogue_page('trial','{PID}',editorial.catalogue_snapshot('trial','{PID}'));",rr=True).stdout)
            assert value['result_counts']['services_total']==4
            T.run_sql(f"""
            DO $test$ DECLARE ctx jsonb; result jsonb; page jsonb; snapshot jsonb; old uuid; chosen jsonb;
            BEGIN
             ctx:=editorial.read_preparation_sites('{PID}','{ITEM}');old:=(ctx->>'item_version_id')::uuid;
             result:=editorial.save_preparation_sites('{PID}','{ITEM}',old,jsonb_build_array(jsonb_build_object('op','add','binding_id',gen_random_uuid(),'address','Nuova scuola senza punto',
              'specific',jsonb_build_object('prestations',jsonb_build_array(jsonb_build_object('code','P','label','P','category','food')),'conditions','[]'::jsonb))),'New site for read check',gen_random_uuid());

             ctx:=editorial.read_preparation_sites('{PID}','{ITEM}');
             SELECT value INTO chosen FROM jsonb_array_elements(ctx->'sites') WHERE value->>'address'='Via prova 1';
             PERFORM editorial.save_preparation_sites('{PID}','{ITEM}',(ctx->>'item_version_id')::uuid,jsonb_build_array(jsonb_build_object('op','update',
              'binding_id',chosen->'binding_id','binding_version_id',chosen->'binding_version_id','site_version_id',chosen->'site_version_id',
              'specific',jsonb_build_object('prestations','[]'::jsonb,'conditions',jsonb_build_array(jsonb_build_object('type','appointment','text','X'))))), 'X without P at first site',gen_random_uuid());
             ctx:=editorial.read_preparation_sites('{PID}','99100000-0000-0000-0000-000000000002');
             PERFORM editorial.save_preparation_sites('{PID}','99100000-0000-0000-0000-000000000002',(ctx->>'item_version_id')::uuid,jsonb_build_array(jsonb_build_object('op','update',
              'binding_id',ctx#>'{{sites,0,binding_id}}','binding_version_id',ctx#>'{{sites,0,binding_version_id}}','site_version_id',ctx#>'{{sites,0,site_version_id}}',
              'specific',jsonb_build_object('prestations',jsonb_build_array(jsonb_build_object('code','P','label','P','category','food')),'conditions',jsonb_build_array(jsonb_build_object('type','appointment','text','X'))))), 'P and X at the same site',gen_random_uuid());
            END $test$;
            """,commit=True)
            T.run_sql(f"""
            DO $test$ DECLARE snapshot jsonb; page jsonb; BEGIN
             snapshot:=editorial.catalogue_snapshot('trial','{PID}');
             page:=editorial.catalogue_page('trial','{PID}',snapshot);
             IF (page#>>'{{result_counts,services_total}}')::integer<>4 OR (page#>>'{{result_counts,services_with_point}}')::integer<>2 OR
              (page#>>'{{result_counts,markers}}')::integer<>1 THEN RAISE EXCEPTION 'service/marker dedup failed: %',page->'result_counts'; END IF;
             IF (SELECT (r->>'site_count')::integer FROM jsonb_array_elements(page->'items') r WHERE r->>'item_id'='{ITEM}')<>2 THEN RAISE EXCEPTION 'missing two bindings'; END IF;
             IF (SELECT r->'place' FROM jsonb_array_elements(page->'items') r WHERE r->>'item_id'='{ITEM}')<>'null'::jsonb THEN RAISE EXCEPTION 'implicit first site'; END IF;
             page:=editorial.catalogue_page('trial','{PID}',snapshot,'{{"site_filters":{{"prestations":["P"]}}}}');
             IF (page#>>'{{result_counts,services_filtered}}')::integer<>2 THEN RAISE EXCEPTION 'site prestation missing'; END IF;
             page:=editorial.catalogue_page('trial','{PID}',snapshot,'{{"site_filters":{{"prestations":["P"],"conditions":["appointment"]}}}}');
             IF (page#>>'{{result_counts,services_filtered}}')::integer<>1 OR page#>>'{{items,0,item_id}}'<>'99100000-0000-0000-0000-000000000002' THEN RAISE EXCEPTION 'cross-site false positive'; END IF;
             PERFORM editorial.catalogue_detail('trial','{PID}','{ITEM}',snapshot);
            END $test$;
            """,rr=True)
            T.run_sql(f"""
            DO $test$ DECLARE ctx jsonb; site jsonb; version uuid; decision uuid; BEGIN
             ctx:=editorial.read_preparation_sites('{PID}','{ITEM}');
             FOR site IN SELECT value FROM jsonb_array_elements(ctx->'sites') LOOP
              version:=(site->>'site_version_id')::uuid;
              decision:=governance.review_revision(version,NULL,'approved','Synthetic publication for read contract');
              PERFORM governance.publish_revision(version,decision,NULL);
             END LOOP;
             version:=(ctx->>'item_version_id')::uuid;
             decision:=governance.review_revision(version,NULL,'approved','Synthetic multisite service');
             PERFORM governance.publish_revision(version,decision,NULL);
            END $test$;
            """,commit=True)
            published=json.loads(T.run_sql("SELECT editorial.catalogue_page('published',NULL,editorial.catalogue_snapshot('published',NULL));",rr=True).stdout)
            assert published['result_counts']['services_total']==1 and published['items'][0]['site_count']==2
            detail=json.loads(T.run_sql("SELECT editorial.catalogue_detail('published',NULL,"+literal(published['items'][0]['id'])+",editorial.catalogue_snapshot('published',NULL));",rr=True).stdout)
            assert len(detail['details']['places'])==2
            assert 'source_key' not in json.dumps(detail['details'])
            if T.run_sql("SELECT to_regprocedure('editorial.read_sites_before_history(uuid,uuid,uuid)') IS NOT NULL").stdout.strip()=='t':
                T.file('revert/104_preparation_history.sql')
            if T.run_sql("SELECT to_regprocedure('editorial.catalogue_released_alias(text,text,text,text)') IS NOT NULL").stdout.strip()=='t':
                T.file('revert/116_published_site_facts.sql')
            T.file('revert/113_catalogue_site_reads.sql')
            T.file('deploy/113_catalogue_site_reads.sql');T.file('verify/113_catalogue_site_reads.sql')
            report.update(passed=True,published_multisite_detail_verified=True,cross_site_false_positive_verified=True,cases=['Initial service counts','Two binding service is one row','Shared site is one marker','No first site','Site prestation filtering','Same-site conjunction rejects missing X','Trial detail','Empty reader lifecycle'])
            self.assertTrue(report['passed'])
        finally:
            T.doClassCleanups()
