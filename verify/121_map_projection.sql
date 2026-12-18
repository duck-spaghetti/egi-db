BEGIN;
SELECT 'editorial.catalogue_map_rows(text,uuid,jsonb,text)'::regprocedure;
SELECT 1 / has_function_privilege('egi_writer','editorial.catalogue_map_rows(text,uuid,jsonb,text)','EXECUTE')::integer;
SELECT 1 / (NOT has_function_privilege('egi_writer','editorial.catalogue_map_root_sites(uuid,jsonb)','EXECUTE'))::integer;
SELECT 1 / (NOT has_function_privilege('egi_writer','editorial.catalogue_map_geography(jsonb,boolean)','EXECUTE'))::integer;
SELECT 1 / has_function_privilege('egi_writer','editorial.catalogue_map_header(text,uuid,jsonb,text)','EXECUTE')::integer;
SELECT 1 / has_function_privilege('egi_writer','editorial.catalogue_map_check(text,uuid,jsonb)','EXECUTE')::integer;
ROLLBACK;
