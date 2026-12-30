-- Verify egi_database:100_preparation_library
BEGIN;
SELECT preparation_id,metadata_revision,binding_kind FROM editorial.preparation_library WHERE false;
SELECT item_id,preparation_id,canonical_service_id FROM editorial.preparation_members WHERE false;
DO $$
DECLARE name text; role_name text;
BEGIN
 FOREACH name IN ARRAY ARRAY['editorial.preparation_library','editorial.preparation_library_grants',
  'editorial.preparation_members','editorial.preparation_library_requests'] LOOP
  FOREACH role_name IN ARRAY ARRAY['egi_writer','egi_editorial'] LOOP
   IF has_table_privilege(role_name,name,'SELECT,INSERT,UPDATE,DELETE,TRUNCATE') THEN
    RAISE EXCEPTION 'private table privilege: % %',role_name,name; END IF;
  END LOOP;
 END LOOP;
 IF has_function_privilege('public','editorial.library_authorize(uuid,text,boolean)','EXECUTE')
  OR has_function_privilege('egi_writer','editorial.register_preparation(uuid,text,text,text,text,text,jsonb,uuid)','EXECUTE')
  OR has_function_privilege('egi_writer','editorial.library_receipt(uuid,text,jsonb,uuid,jsonb)','EXECUTE')
  OR NOT has_function_privilege('egi_writer','editorial.read_preparation_item(uuid,uuid,uuid)','EXECUTE') THEN
  RAISE EXCEPTION 'library function privilege mismatch'; END IF;
 IF EXISTS(SELECT FROM pg_proc p JOIN pg_namespace n ON n.oid=p.pronamespace
  WHERE n.nspname='editorial' AND p.proname IN ('library_actor','library_authorize',
   'register_preparation','set_preparation_grants','register_preparation_member','activate_preparation_run',
   'preparation_descriptor','list_preparations','list_preparation_items','read_preparation_item','read_preparation_archive','resolve_preparation_item')
  AND (NOT p.prosecdef OR NOT coalesce(p.proconfig,'{}') @> ARRAY['search_path=pg_catalog, pg_temp'])) THEN
  RAISE EXCEPTION 'library trusted function configuration mismatch'; END IF;
END $$;
ROLLBACK;
