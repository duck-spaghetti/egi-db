-- Verify egi_database:110_catalogue_reads
BEGIN;
DO $$ DECLARE signature text; BEGIN
 FOREACH signature IN ARRAY ARRAY[
 'editorial.catalogue_snapshot(text,uuid)',
 'editorial.catalogue_page(text,uuid,jsonb,jsonb,integer,integer,text)',
 'editorial.catalogue_taxonomy(text,uuid,jsonb,text)',
 'editorial.catalogue_facets(text,uuid,jsonb,jsonb,text)',
 'editorial.catalogue_detail(text,uuid,uuid,jsonb,text)'] LOOP
  IF NOT EXISTS(SELECT FROM pg_proc WHERE oid=signature::regprocedure AND prosecdef AND provolatile='s'
   AND proconfig @> ARRAY['search_path=pg_catalog, pg_temp']) OR
   NOT has_function_privilege('egi_writer',signature,'EXECUTE') OR
   EXISTS(SELECT FROM aclexplode((SELECT proacl FROM pg_proc WHERE oid=signature::regprocedure)) WHERE grantee=0 AND privilege_type='EXECUTE') THEN
   RAISE EXCEPTION 'unsafe catalogue reader %',signature; END IF;
 END LOOP;
 IF has_table_privilege('egi_writer','editorial.catalogue_read_revisions','SELECT') OR
    has_table_privilege('egi_writer','editorial.catalogue_read_revisions','UPDATE') OR
    has_function_privilege('egi_writer','editorial.catalogue_rows(text,uuid,text)','EXECUTE') OR
    (SELECT count(*) FROM editorial.catalogue_read_revisions)<>1 OR
    NOT EXISTS(SELECT FROM pg_trigger WHERE tgrelid='governance.working_heads'::regclass AND tgname='catalogue_read_revision') OR
    NOT EXISTS(SELECT FROM pg_trigger WHERE tgrelid='editorial.preparation_work_heads'::regclass AND tgname='catalogue_read_revision') THEN
  RAISE EXCEPTION 'unsafe catalogue revision boundary'; END IF;
END $$;
ROLLBACK;
