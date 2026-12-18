BEGIN;
SELECT 'editorial.catalogue_compact_places(jsonb)'::regprocedure;
SELECT 1 / (NOT has_function_privilege('egi_writer','editorial.catalogue_compact_places(jsonb)','EXECUTE'))::integer;
SELECT 'editorial.catalogue_filter_document(jsonb,text,uuid,text)'::regprocedure;
SELECT 1 / (NOT has_function_privilege('egi_writer','editorial.catalogue_filter_document(jsonb,text,uuid,text)','EXECUTE'))::integer;
SELECT 'editorial.catalogue_binding_matches(jsonb,jsonb)'::regprocedure;
SELECT 1 / (NOT has_function_privilege('egi_writer','editorial.catalogue_binding_matches(jsonb,jsonb)','EXECUTE'))::integer;
ROLLBACK;
