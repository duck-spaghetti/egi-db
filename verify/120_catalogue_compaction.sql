BEGIN;
SELECT 'editorial.catalogue_compact_places(jsonb)'::regprocedure;
SELECT 1 / (NOT has_function_privilege('egi_writer','editorial.catalogue_compact_places(jsonb)','EXECUTE'))::integer;
SELECT 'editorial.catalogue_filter_document(jsonb,text,uuid,text)'::regprocedure;
SELECT 1 / (NOT has_function_privilege('egi_writer','editorial.catalogue_filter_document(jsonb,text,uuid,text)','EXECUTE'))::integer;
ROLLBACK;
