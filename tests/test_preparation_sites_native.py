"""Run the approved owned-sites contract on a lightweight disposable native target.

The single lifecycle preserves the same initial data for rollback-only scenarios,
then commits two-session contenders before checking retained-history rollback.
No external dataset or application listener is used.
"""
import json
import os
from pathlib import Path
import shutil
import unittest

import test_catalogue_reader_native as catalogue

PID, ITEM, literal = catalogue.PID, catalogue.ITEM, catalogue.literal


def exercise_sites(T):
    """Return scenario evidence after real root/private writes, ACL/CAS and lifecycle checks."""
    report={'cases':[]}
    T.file('verify/115_preparation_sites.sql')
    row=json.loads(T.run_sql(f"SELECT editorial.read_preparation_sites('{PID}','{ITEM}');").stdout)
    assert len(row['sites'])==1 and row['selection_required']
    report['cases'].append('Legacy canonical binding visible without implicit selection')
    try:
        T.run_sql(f"SELECT editorial.resolve_preparation_site('{PID}','{ITEM}',NULL,NULL,NULL,NULL);")
    except AssertionError as error:
        assert 'site_selection_required' in str(error)
    else:raise AssertionError('missing selected binding accepted')
    report['cases'].append('Null binding refused even for one site')
    result=T.run_sql(f"""
DO $test$ DECLARE ctx jsonb; body jsonb; rev uuid; service uuid; site uuid; other uuid; scoped jsonb; pages jsonb;
BEGIN
 ctx:=editorial.read_preparation_sites('{PID}','{ITEM}');
 SELECT canonical_service_id INTO service FROM editorial.preparation_members WHERE item_id='{ITEM}';
 site:=(ctx#>>'{{sites,0,site_id}}')::uuid;
 body:=editorial.revision_body((ctx->>'item_version_id')::uuid);
 other:=pg_temp.save('location','{{"location_kind":"address","coordinate_state":"unknown","addresses":[{{"formatted":"Via Giolitti 241/g"}}]}}');
 SELECT entity_id INTO other FROM data.location_revisions WHERE revision_id=other;
 body:=jsonb_set(body-'place','{{places}}',coalesce(body->'places',jsonb_build_array(body->'place'))||jsonb_build_array(jsonb_build_object('location_id',other,
  'specific',jsonb_build_object('schedules',jsonb_build_array(jsonb_build_object('text','Lunedi scuola')),'prestations','[]'::jsonb))));
 rev:=governance.save_revision('service',service,(ctx->>'item_version_id')::uuid,NULL,body,'Add independent school site');
 PERFORM editorial.catalogue_record('preview-placed',0,rev,'{{}}',gen_random_uuid(),'multisite-fixture','{{}}');
 scoped:=editorial.read_preparation_sites('{PID}','{ITEM}');
 IF jsonb_array_length(scoped->'sites')<>2 THEN RAISE EXCEPTION 'expected two sites'; END IF;
 IF EXISTS(SELECT FROM jsonb_array_elements(scoped->'sites') s WHERE s->>'site_id'=other::text AND s#>>'{{geography,latitude}}' IS NOT NULL) THEN
  RAISE EXCEPTION 'new address inherited coordinates'; END IF;
 IF NOT EXISTS(SELECT FROM jsonb_array_elements(scoped->'sites') s WHERE s->>'site_id'=site::text AND s#>>'{{geography,latitude}}'='41.9') THEN
  RAISE EXCEPTION 'old site point changed'; END IF;
 IF jsonb_array_length(editorial.revision_body(rev)->'places')<>2 THEN RAISE EXCEPTION 'aggregate lost sibling'; END IF;
 IF editorial.resolve_preparation_item('{PID}','{ITEM}',rev)->>'location_id' IS NOT NULL THEN RAISE EXCEPTION 'implicit first site'; END IF;
END $test$;
""",helpers=True)
    report['cases'].append('Two real canonical bindings roundtrip and new Giolitti241/g has no inherited point')
    T.run_sql(f"""
DO $test$ DECLARE ctx jsonb; op jsonb; result jsonb; nextctx jsonb; old uuid; binding uuid:=gen_random_uuid();
 attempt jsonb; child uuid; childitem uuid; version uuid; target jsonb; impact jsonb; geo jsonb; receipt uuid:=gen_random_uuid(); prior jsonb;
BEGIN
 ctx:=editorial.read_preparation_sites('{PID}','{ITEM}');old:=(ctx->>'item_version_id')::uuid;
 op:=jsonb_build_array(jsonb_build_object('op','add','binding_id',binding,'address','Via Giolitti 241/g',
  'specific',jsonb_build_object('schedules',jsonb_build_array(jsonb_build_object('text','Scuola lunedi')),'prestations','[]'::jsonb)));
 result:=editorial.save_preparation_sites('{PID}','{ITEM}',old,op,'New school site',receipt);
 IF result IS DISTINCT FROM editorial.save_preparation_sites('{PID}','{ITEM}',old,op,'New school site',receipt) THEN RAISE EXCEPTION 'retry mismatch'; END IF;
 nextctx:=editorial.read_preparation_sites('{PID}','{ITEM}');
 IF jsonb_array_length(nextctx->'sites')<>2 THEN RAISE EXCEPTION 'missing school'; END IF;
 IF jsonb_array_length(editorial.read_preparation_sites('{PID}','{ITEM}',old)->'sites')<>1 THEN RAISE EXCEPTION 'history overwritten'; END IF;
 SELECT value INTO target FROM jsonb_array_elements(nextctx->'sites') WHERE value->>'binding_id'=binding::text;
 IF target#>>'{{geography,latitude}}' IS NOT NULL OR target#>>'{{effective,schedules,0,text}}'<>'Scuola lunedi' THEN RAISE EXCEPTION 'site-specific facts lost'; END IF;
 attempt:=editorial.prepare_preparation_union((SELECT jsonb_agg(jsonb_build_object('preparation_id',preparation_id,
  'expected_metadata_revision',metadata_revision) ORDER BY preparation_id) FROM editorial.preparation_library WHERE preparation_id IN ('{PID}','99000000-0000-0000-0000-000000000002')),'Owned child',gen_random_uuid());
 attempt:=editorial.confirm_preparation_union((attempt->>'attempt_id')::uuid,attempt->>'digest',gen_random_uuid());
 child:=(attempt->>'preparation_id')::uuid;
 SELECT item_id INTO childitem FROM editorial.preparation_members WHERE preparation_id=child AND canonical_service_id=(SELECT canonical_service_id FROM editorial.preparation_members WHERE item_id='{ITEM}');
 ctx:=editorial.read_preparation_sites(child,childitem);
 IF jsonb_array_length(ctx->'sites')<>2 THEN RAISE EXCEPTION 'union did not freeze sites'; END IF;
 prior:=ctx->'sites';
 result:=editorial.save_preparation_work(child,childitem,(ctx->>'item_version_id')::uuid,'{{"name":"Independent common name"}}','Da verificare','Common field only',gen_random_uuid());
 ctx:=editorial.read_preparation_sites(child,childitem);
 IF ctx->'sites' IS DISTINCT FROM prior THEN RAISE EXCEPTION 'common edit changed site versions'; END IF;
 target:=ctx#>'{{sites,0}}';
 IF target->>'target_kind'<>'derived' OR EXISTS(SELECT FROM data.components WHERE component_id=(target->>'binding_id')::uuid) THEN RAISE EXCEPTION 'child borrowed canonical binding'; END IF;
 version:=(ctx->>'item_version_id')::uuid;
 impact:=editorial.read_preparation_site_impact(child,childitem,version,(target->>'binding_id')::uuid,(target->>'binding_version_id')::uuid,(target->>'site_version_id')::uuid,'single');
 geo:=jsonb_build_object('schema_version',1,'decision_id',gen_random_uuid(),'review_id',gen_random_uuid(),'state','accepted_approximate',
  'latitude',41.91,'longitude',12.51,'precision','street','method','manual','directions','Ingresso scuola','banner','app. sulla via','useful',true,'verification_intent',false,'reason','Private chosen site');
 receipt:=gen_random_uuid();
 result:=editorial.write_preparation_site_geography(child,childitem,version,(target->>'binding_id')::uuid,(target->>'binding_version_id')::uuid,(target->>'site_version_id')::uuid,'single',impact,geo,receipt);
 IF result IS DISTINCT FROM editorial.write_preparation_site_geography(child,childitem,version,(target->>'binding_id')::uuid,(target->>'binding_version_id')::uuid,(target->>'site_version_id')::uuid,'single',impact,geo,receipt) THEN RAISE EXCEPTION 'private geo retry mismatch'; END IF;
 IF editorial.read_preparation_sites('{PID}','{ITEM}') IS DISTINCT FROM nextctx THEN RAISE EXCEPTION 'private change altered parent'; END IF;
 IF EXISTS(SELECT FROM governance.published_heads) THEN RAISE EXCEPTION 'publication changed'; END IF;
END $test$;
""",helpers=True)
    report['cases'].append('Root add/retry/history and derived frozen bindings/geography stay private')
    for scope in ('single','shared'):
        T.run_sql(f"""
DO $test$ DECLARE ctx jsonb; target jsonb; impact jsonb; geo jsonb; result jsonb; other jsonb; request uuid:=gen_random_uuid(); before_heads text;
BEGIN
 ctx:=editorial.read_preparation_sites('{PID}','{ITEM}');target:=ctx#>'{{sites,0}}';
 other:=editorial.read_preparation_sites('{PID}','99100000-0000-0000-0000-000000000002');
 impact:=editorial.read_preparation_site_impact('{PID}','{ITEM}',(ctx->>'item_version_id')::uuid,(target->>'binding_id')::uuid,(target->>'binding_version_id')::uuid,(target->>'site_version_id')::uuid,'{scope}');
 geo:=jsonb_build_object('schema_version',1,'decision_id',gen_random_uuid(),'review_id',gen_random_uuid(),'state','accepted_approximate',
  'latitude',41.93,'longitude',12.53,'precision','street','method','manual','directions','Ingresso laterale','banner','app. sulla via','useful',true,'verification_intent',false,'reason','Explicit selected impact');
 result:=editorial.write_preparation_site_geography('{PID}','{ITEM}',(ctx->>'item_version_id')::uuid,(target->>'binding_id')::uuid,(target->>'binding_version_id')::uuid,(target->>'site_version_id')::uuid,'{scope}',impact,geo,request);
 IF jsonb_array_length(result->'affected')<>(CASE WHEN '{scope}'='single' THEN 1 ELSE 2 END) THEN RAISE EXCEPTION 'wrong affected receipt'; END IF;
 IF result IS DISTINCT FROM editorial.write_preparation_site_geography('{PID}','{ITEM}',(ctx->>'item_version_id')::uuid,(target->>'binding_id')::uuid,(target->>'binding_version_id')::uuid,(target->>'site_version_id')::uuid,'{scope}',impact,geo,request) THEN RAISE EXCEPTION 'root retry mismatch'; END IF;
 IF '{scope}'='single' AND (editorial.read_preparation_sites('{PID}','99100000-0000-0000-0000-000000000002') IS DISTINCT FROM other OR result->>'site_id'=target->>'site_id' OR result->'address_id_map'='{{}}'::jsonb) THEN RAISE EXCEPTION 'single changed sibling or failed address mapping'; END IF;
 IF '{scope}'='shared' AND NOT EXISTS(SELECT FROM data.service_places p JOIN governance.working_heads h USING(entity_id,revision_id) JOIN data.service_place_details d USING(revision_id,component_id)
  WHERE p.entity_id=(SELECT canonical_service_id FROM editorial.preparation_members WHERE item_id='99100000-0000-0000-0000-000000000002') AND d.location_revision_id=(result->>'site_version_id')::uuid) THEN RAISE EXCEPTION 'shared did not freeze affected sibling'; END IF;
END $test$;
""",helpers=True)
        report['cases'].append('Root '+scope+' geometry: exact affected receipt, sibling isolation and retry')
    T.run_sql(f"""
DO $test$ DECLARE ctx jsonb; target jsonb; result jsonb; binding uuid:=gen_random_uuid(); instance uuid:=gen_random_uuid(); denied boolean:=false;
BEGIN
 ctx:=editorial.read_preparation_sites('{PID}','{ITEM}');
 result:=editorial.save_preparation_sites('{PID}','{ITEM}',(ctx->>'item_version_id')::uuid,
  jsonb_build_array(jsonb_build_object('op','add','binding_id',binding,'address','Via scuola 2')),'Second explicit site',gen_random_uuid());
 PERFORM editorial.configure_local_operator('10000000-0000-0000-0000-000000000001');
 PERFORM editorial.start_local_instance(instance);PERFORM editorial.open_local_session(instance,repeat('b',64));
 PERFORM editorial.verify_local_session(instance,repeat('b',64),'geography','{PID}','{ITEM}',true);
 ctx:=editorial.read_preparation_sites('{PID}','{ITEM}');
 SELECT value INTO target FROM jsonb_array_elements(ctx->'sites') WHERE value->>'binding_id'=binding::text;
 result:=editorial.resolve_preparation_site('{PID}','{ITEM}',(ctx->>'item_version_id')::uuid,binding,(target->>'binding_version_id')::uuid,(target->>'site_version_id')::uuid,'edit');
 PERFORM editorial.local_geographic_actor((target->>'site_id')::uuid,true);
 BEGIN
  PERFORM editorial.local_geographic_actor((SELECT (v->>'site_id')::uuid FROM jsonb_array_elements(ctx->'sites') v WHERE v->>'binding_id'<>binding::text LIMIT 1),true);
 EXCEPTION WHEN insufficient_privilege THEN denied:=true; END;
 IF NOT denied THEN RAISE EXCEPTION 'helper accepted unselected sibling'; END IF;
 PERFORM set_config('egi.selected_site_binding',gen_random_uuid()::text,true);denied:=false;
 BEGIN PERFORM editorial.local_geographic_actor((target->>'site_id')::uuid,true);
 EXCEPTION WHEN insufficient_privilege THEN denied:=true; END;
 IF NOT denied THEN RAISE EXCEPTION 'forged target accepted'; END IF;
END $test$;
""",helpers=True)
    report['cases'].append('Actual B101 session: selected site allowed, sibling and forged binding denied')
    T.run_sql(f"""
DO $test$ DECLARE result jsonb; ctx jsonb; target jsonb; denied boolean:=false;
BEGIN
 ctx:=editorial.read_preparation_sites('99000000-0000-0000-0000-000000000002','99100000-0000-0000-0000-000000000005');
 UPDATE editorial.preparation_library SET state='archived' WHERE preparation_id='99000000-0000-0000-0000-000000000002';
 BEGIN
  PERFORM editorial.authorize_site_receipt('{PID}','{ITEM}',jsonb_build_object('affected',jsonb_build_array(
   jsonb_build_object('preparation_id','{PID}','item_id','{ITEM}'),
   jsonb_build_object('preparation_id','99000000-0000-0000-0000-000000000002','item_id','99100000-0000-0000-0000-000000000005'))));
 EXCEPTION WHEN object_not_in_prerequisite_state THEN denied:=true; END;
 IF NOT denied THEN RAISE EXCEPTION 'receipt retained edit on archived peer'; END IF;
END $test$;
""")
    report['cases'].append('Receipt reauthorization checks every affected preparation current state')
    T.run_sql(f"""
DO $test$ DECLARE ctx jsonb; target jsonb; result jsonb; binding uuid:=gen_random_uuid(); impact jsonb; geo jsonb;
BEGIN
 ctx:=editorial.read_preparation_sites('{PID}','{ITEM}');
 result:=editorial.save_preparation_sites('{PID}','{ITEM}',(ctx->>'item_version_id')::uuid,
  jsonb_build_array(jsonb_build_object('op','add','binding_id',binding,'address','Via scuola isolata 3')),'Independent site',gen_random_uuid());
 ctx:=editorial.read_preparation_sites('{PID}','{ITEM}');
 SELECT value INTO target FROM jsonb_array_elements(ctx->'sites') WHERE value->>'binding_id'=binding::text;
 impact:=editorial.read_preparation_site_impact('{PID}','{ITEM}',(ctx->>'item_version_id')::uuid,binding,(target->>'binding_version_id')::uuid,(target->>'site_version_id')::uuid,'single');
 IF impact->'requires_detachment' IS DISTINCT FROM 'false'::jsonb THEN RAISE EXCEPTION 'unshared site detached'; END IF;
 geo:=jsonb_build_object('schema_version',1,'decision_id',gen_random_uuid(),'review_id',gen_random_uuid(),'state','accepted_approximate',
  'latitude',41.94,'longitude',12.54,'precision','street','method','manual','directions','Scuola','banner','app. sulla via','useful',true,'verification_intent',false,'reason','Adopt isolated site');
 result:=editorial.write_preparation_site_geography('{PID}','{ITEM}',(ctx->>'item_version_id')::uuid,binding,(target->>'binding_version_id')::uuid,(target->>'site_version_id')::uuid,'single',impact,geo,gen_random_uuid());
 IF result->>'site_id'<>target->>'site_id' OR result->>'site_version_id'=target->>'site_version_id' THEN RAISE EXCEPTION 'unshared identity lost'; END IF;
END $test$;
""",helpers=True)
    report['cases'].append('Unshared location keeps its stable identity when its point changes')
    # Revert must preserve the previous cardinality when no new owned history exists.
    identity_fix=T.run_sql("SELECT to_regprocedure('editorial.normalise_private_sites(uuid,jsonb)') IS NOT NULL;").stdout.strip()=='t'
    if identity_fix:T.file('revert/117_private_site_identity.sql')
    T.file('revert/115_preparation_sites.sql')
    T.file('deploy/115_preparation_sites.sql')
    T.file('verify/115_preparation_sites.sql')
    if identity_fix:
        T.file('deploy/117_private_site_identity.sql');T.file('verify/117_private_site_identity.sql')
    report['cases'].append('Empty lifecycle revert/deploy/verify on populated legacy fixture')
    T.run_sql(f"""
DO $test$ DECLARE ctx jsonb; target jsonb; denied boolean:=false; impact jsonb; extra uuid; body jsonb;
BEGIN
 ctx:=editorial.read_preparation_sites('{PID}','{ITEM}');target:=ctx#>'{{sites,0}}';
 BEGIN
  PERFORM editorial.resolve_preparation_site('{PID}','{ITEM}',(ctx->>'item_version_id')::uuid,(target->>'binding_id')::uuid,gen_random_uuid(),(target->>'site_version_id')::uuid,'edit');
 EXCEPTION WHEN serialization_failure THEN denied:=true; END;
 IF NOT denied THEN RAISE EXCEPTION 'wrong binding version accepted'; END IF;
 denied:=false;
 BEGIN
  PERFORM editorial.resolve_preparation_site('{PID}','{ITEM}',(ctx->>'item_version_id')::uuid,gen_random_uuid(),NULL,NULL,'read');
 EXCEPTION WHEN no_data_found THEN denied:=true; END;
 IF NOT denied THEN RAISE EXCEPTION 'foreign binding accepted'; END IF;
 extra:=pg_temp.save('service',jsonb_build_object('name','Outside library','delivery_mode','in_person',
  'place',jsonb_build_object('location_id',target->'site_id')));
 denied:=false;
 BEGIN
  PERFORM editorial.read_preparation_site_impact('{PID}','{ITEM}',(ctx->>'item_version_id')::uuid,(target->>'binding_id')::uuid,(target->>'binding_version_id')::uuid,(target->>'site_version_id')::uuid,'shared');
 EXCEPTION WHEN insufficient_privilege THEN denied:=true; END;
 IF NOT denied THEN RAISE EXCEPTION 'unowned shared impact accepted'; END IF;
END $test$;
""",helpers=True)
    report['cases'].append('Foreign binding, stale binding and unowned shared service fail closed')
    from concurrent.futures import ThreadPoolExecutor
    import uuid
    ctx=json.loads(T.run_sql(f"SELECT editorial.read_preparation_sites('{PID}','{ITEM}');").stdout)
    target=ctx['sites'][0];request=str(uuid.uuid4())
    operations=[dict(op='update',binding_id=target['binding_id'],binding_version_id=target['binding_version_id'],site_version_id=target['site_version_id'],specific=dict(directions='Entrada scuola'))]
    command=f"SELECT editorial.save_preparation_sites('{PID}','{ITEM}','{ctx['item_version_id']}',{literal(operations)}::jsonb,'Concurrent retry','{request}');"
    with ThreadPoolExecutor(max_workers=2) as pool:
        outputs=list(pool.map(lambda _:json.loads(T.run_sql(command,commit=True).stdout),range(2)))
    assert outputs[0]==outputs[1]
    report['cases'].append('Two real sessions retry same request: one version, same receipt')
    ctx=json.loads(T.run_sql(f"SELECT editorial.read_preparation_sites('{PID}','{ITEM}');").stdout);target=ctx['sites'][0]
    operations=[dict(op='update',binding_id=target['binding_id'],binding_version_id=target['binding_version_id'],site_version_id=target['site_version_id'],specific=dict(directions='Secondo ingresso'))]
    def contender(_):
        """Use two independently committed sessions against the same exact head."""
        command=f"SELECT editorial.save_preparation_sites('{PID}','{ITEM}','{ctx['item_version_id']}',{literal(operations)}::jsonb,'Concurrent CAS','{uuid.uuid4()}');"
        return T.run_sql(command,commit=True,ok=False)
    with ThreadPoolExecutor(max_workers=2) as pool:outputs=list(pool.map(contender,range(2)))
    assert sorted(value.returncode==0 for value in outputs)==[False,True]
    assert any('40001' in value.stderr for value in outputs)
    report['cases'].append('Two distinct confirmations: one commit, one actual SQL40001')
    before=T.run_sql(f"SELECT editorial.read_preparation_sites('{PID}','{ITEM}');").stdout
    try:T.file('revert/115_preparation_sites.sql')
    except AssertionError as error:assert 'owned_site_history_retained' in str(error)
    else:raise AssertionError('populated history was reverted')
    assert before==T.run_sql(f"SELECT editorial.read_preparation_sites('{PID}','{ITEM}');").stdout
    report['cases'].append('Populated revert refused55000, owned history remains readable unchanged')
    return report


@unittest.skipUnless(os.getenv('EGI_SITES_NATIVE') == '1', 'requires explicit owned native sites fixture')
class PreparationSitesNativeTests(unittest.TestCase):
    """Keep fixture ownership and the disk floor explicit for every native invocation."""

    def test_sites_contract(self):
        """Exercise the complete sites contract, always closing the owned resource."""
        self.assertGreater(shutil.disk_usage(Path(__file__)).free / 2**30, 15)
        T=catalogue.CatalogueReaderTests
        try:
            T.setUpClass()
            result=exercise_sites(T)
            self.assertEqual(len(result['cases']), 14)
        finally:
            T.doClassCleanups()


if __name__ == '__main__':
    unittest.main()
