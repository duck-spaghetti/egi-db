"""Preserve caller-selected IDs for a fresh private site; never rekey it as an origin."""
import os
from pathlib import Path
import shutil
import unittest

import test_catalogue_reader_native as fixtures


@unittest.skipUnless(os.getenv('EGI_PRIVATE_SITE_IDENTITY_NATIVE')=='1','requires explicit owned private-identity fixture')
class PrivateSiteIdentityTests(unittest.TestCase):
    """Use actual union/site writers, receipts, resolver, and retained work versions."""

    def test_new_private_site_identity_retry_isolation_and_reversibility(self):
        """A new binding keeps its IDs while inherited sites remain separately namespaced."""
        self.assertGreater(shutil.disk_usage(Path(__file__)).free/2**30,15)
        T=fixtures.CatalogueReaderTests
        old_root=fixtures.ROOT
        if os.getenv('EGI_PRIVATE_SITE_TEST_SOURCE'):
            fixtures.ROOT=Path(os.environ['EGI_PRIVATE_SITE_TEST_SOURCE'])
        try:
            T.setUpClass()
            T.run_sql("""
CREATE TABLE public.private_identity_fixture(pid uuid,item uuid,binding uuid,version uuid,before_sites jsonb);
DO $test$ DECLARE attempt jsonb; child uuid; item uuid; before jsonb; after jsonb; op jsonb; result jsonb;
 binding uuid:=gen_random_uuid();request uuid:=gen_random_uuid();prior jsonb; version_count bigint;
BEGIN
 attempt:=editorial.prepare_preparation_union((SELECT jsonb_agg(jsonb_build_object('preparation_id',preparation_id,
  'expected_metadata_revision',metadata_revision) ORDER BY preparation_id) FROM editorial.preparation_library
  WHERE preparation_id IN ('99000000-0000-0000-0000-000000000001','99000000-0000-0000-0000-000000000002')),'Private identity fixture',gen_random_uuid());
 attempt:=editorial.confirm_preparation_union((attempt->>'attempt_id')::uuid,attempt->>'digest',gen_random_uuid());child:=(attempt->>'preparation_id')::uuid;
 SELECT m.item_id INTO item FROM editorial.preparation_members m WHERE m.preparation_id=child AND m.canonical_service_id=
  (SELECT canonical_service_id FROM editorial.preparation_members WHERE item_id='99100000-0000-0000-0000-000000000001');
 before:=editorial.read_preparation_sites(child,item);
 prior:=editorial.read_preparation_sites('99000000-0000-0000-0000-000000000001','99100000-0000-0000-0000-000000000001');
 SELECT count(*) INTO version_count FROM editorial.preparation_work_versions WHERE item_id=item;
 op:=jsonb_build_array(jsonb_build_object('op','add','binding_id',binding,'address','New private SNC','specific',jsonb_build_object('directions','Only this private site')));
 result:=editorial.save_preparation_sites(child,item,(before->>'item_version_id')::uuid,op,'New private binding identity',request);
 after:=editorial.read_preparation_sites(child,item);
 IF NOT EXISTS(SELECT FROM jsonb_array_elements(after->'sites') s WHERE s->>'binding_id'=binding::text) THEN
  RAISE EXCEPTION 'new_private_binding_rekeyed'; END IF;
 IF after IS DISTINCT FROM editorial.read_preparation_sites(child,item) THEN RAISE EXCEPTION 'private IDs changed between reads'; END IF;
 IF EXISTS(SELECT FROM jsonb_array_elements(after->'sites') s WHERE s->>'owner_item_id' IS DISTINCT FROM item::text OR s->>'location_id' IS NOT NULL) THEN
  RAISE EXCEPTION 'private namespace or owner lost'; END IF;
 IF (SELECT count(*) FROM editorial.preparation_work_versions WHERE item_id=item)<>version_count+1 THEN RAISE EXCEPTION 'extra work version'; END IF;
 IF result IS DISTINCT FROM editorial.save_preparation_sites(child,item,(before->>'item_version_id')::uuid,op,'New private binding identity',request) THEN RAISE EXCEPTION 'replay changed receipt'; END IF;
 IF after IS DISTINCT FROM editorial.read_preparation_sites(child,item) THEN RAISE EXCEPTION 'replay changed head'; END IF;
 BEGIN
  PERFORM editorial.save_preparation_sites(child,item,(before->>'item_version_id')::uuid,op,'Stale private write',gen_random_uuid());
  RAISE EXCEPTION 'stale version accepted';
 EXCEPTION WHEN serialization_failure THEN NULL; END;

 IF prior IS DISTINCT FROM editorial.read_preparation_sites('99000000-0000-0000-0000-000000000001','99100000-0000-0000-0000-000000000001') OR EXISTS(SELECT FROM governance.published_heads) THEN RAISE EXCEPTION 'parent or public changed'; END IF;
 INSERT INTO public.private_identity_fixture VALUES(child,item,binding,(after->>'item_version_id')::uuid,after->'sites');
END $test$;
""",helpers=True,commit=True)
            before=T.run_sql('SELECT to_jsonb(f) FROM public.private_identity_fixture f;').stdout
            T.run_sql("""DO $test$ DECLARE f record; ctx jsonb; site jsonb; BEGIN
 SELECT * INTO f FROM public.private_identity_fixture;ctx:=editorial.read_preparation_sites(f.pid,f.item);
 SELECT value INTO site FROM jsonb_array_elements(ctx->'sites') WHERE value->>'binding_id'=f.binding::text;
 PERFORM editorial.resolve_preparation_site(f.pid,f.item,f.version,f.binding,(site->>'binding_version_id')::uuid,(site->>'site_version_id')::uuid,'edit');
 IF to_regprocedure('editorial.normalise_private_sites(uuid,jsonb)') IS NOT NULL THEN
  BEGIN
   PERFORM editorial.normalise_private_sites(f.item,jsonb_build_array(site||jsonb_build_object('owner_item_id',gen_random_uuid())));
   RAISE EXCEPTION 'foreign owner accepted';
  EXCEPTION WHEN invalid_parameter_value THEN NULL; END;
  BEGIN
   PERFORM editorial.normalise_private_sites(f.item,jsonb_build_array((site-'owner_item_id')||jsonb_build_object('geography','{"latitude":41.91,"longitude":12.51}'::jsonb)));
   RAISE EXCEPTION 'unowned existing point accepted';
  EXCEPTION WHEN invalid_parameter_value THEN NULL; END;
 END IF;

 BEGIN
  PERFORM editorial.save_preparation_sites(f.pid,f.item,f.version,jsonb_build_array(jsonb_build_object('op','add','binding_id',gen_random_uuid(),'address','Forged owner','owner_item_id',gen_random_uuid())),'Rejected unknown owner field',gen_random_uuid());
  RAISE EXCEPTION 'forged owner accepted';
 EXCEPTION WHEN invalid_parameter_value THEN NULL; END;
END $test$;""")
            if T.run_sql("SELECT to_regprocedure('editorial.commit_sites_before_owned_identity(uuid,uuid,uuid,jsonb,jsonb,text,uuid)') IS NOT NULL;").stdout.strip()=='t':
                history=T.run_sql("SELECT to_regprocedure('editorial.read_sites_before_history(uuid,uuid,uuid)') IS NOT NULL;").stdout.strip()=='t'
                if history:T.file('revert/104_preparation_history.sql')
                T.file('verify/117_private_site_identity.sql');T.file('revert/117_private_site_identity.sql')
                T.run_sql("DO $test$ DECLARE f record; BEGIN SELECT * INTO f FROM public.private_identity_fixture;IF editorial.read_preparation_sites(f.pid,f.item)->'sites' IS DISTINCT FROM f.before_sites THEN RAISE EXCEPTION 'revert changed retained IDs';END IF;END $test$;")
                T.file('deploy/117_private_site_identity.sql');T.file('verify/117_private_site_identity.sql')
                if history:T.file('deploy/104_preparation_history.sql');T.file('verify/104_preparation_history.sql')
            self.assertEqual(before,T.run_sql('SELECT to_jsonb(f) FROM public.private_identity_fixture f;').stdout)
        finally:
            T.doClassCleanups()
            fixtures.ROOT=old_root
