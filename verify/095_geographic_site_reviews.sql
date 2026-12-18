SELECT 1 / (count(*)=4)::int FROM information_schema.columns WHERE table_schema='editorial'
 AND table_name='geographic_reviews' AND column_name IN ('binding_id','binding_version_id','site_id','site_version_id');
SELECT 1 / (NOT has_table_privilege('egi_writer','editorial.geographic_site_receipts','SELECT,INSERT,UPDATE,DELETE'))::int;
SELECT 1 / (NOT has_table_privilege('egi_editorial','editorial.geographic_site_receipts','SELECT,INSERT,UPDATE,DELETE'))::int;
SELECT 1 / (count(*)=5)::int FROM pg_proc WHERE oid IN (
 'editorial.start_geographic_site_review(jsonb,jsonb,jsonb,jsonb,uuid)'::regprocedure,
 'editorial.decide_geographic_site_review(uuid,jsonb,jsonb,jsonb,uuid)'::regprocedure,
 'editorial.read_geographic_site(uuid,uuid,uuid)'::regprocedure,
 'editorial.read_geographic_site_review(uuid,integer,integer)'::regprocedure,
 'editorial.list_geographic_site_reviews(uuid,uuid,uuid,integer,integer)'::regprocedure)
 AND prosecdef AND proconfig @> ARRAY['search_path=pg_catalog, pg_temp']
 AND has_function_privilege('egi_writer',oid,'EXECUTE') AND NOT has_function_privilege('public',oid,'EXECUTE');
SELECT 1 / (NOT has_function_privilege('egi_writer','editorial.geographic_site_projection(uuid,uuid,uuid,uuid,uuid,jsonb)','EXECUTE'))::int;
SELECT 1 / (count(*)=1)::int FROM pg_trigger WHERE tgrelid='editorial.geographic_site_receipts'::regclass
 AND tgname='geographic_site_receipts_immutable' AND NOT tgisinternal;
