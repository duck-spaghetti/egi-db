BEGIN;
DO $$ BEGIN
 IF to_regclass('editorial.publication_contributors') IS NULL OR
 NOT has_function_privilege('egi_library_operator','editorial.record_publication_contributor(uuid,uuid,uuid,uuid,uuid,uuid)','EXECUTE') OR
 has_function_privilege('egi_writer','editorial.record_publication_contributor(uuid,uuid,uuid,uuid,uuid,uuid)','EXECUTE') OR
 NOT has_function_privilege('egi_writer','editorial.catalogue_contributors(uuid,uuid,jsonb,integer,integer)','EXECUTE') OR
 has_function_privilege('egi_writer','editorial.catalogue_base_snapshot(text,uuid)','EXECUTE') OR
 has_table_privilege('egi_writer','editorial.publication_contributors','SELECT') OR
 NOT EXISTS(SELECT FROM pg_trigger WHERE tgrelid='editorial.publication_contributors'::regclass AND tgname='publication_contributors_immutable') OR
 NOT EXISTS(SELECT FROM pg_trigger WHERE tgrelid='editorial.publication_contributors'::regclass AND tgname='catalogue_read_revision') THEN
  RAISE EXCEPTION 'unsafe publication contributor boundary'; END IF;
END $$;
ROLLBACK;
