SELECT 1 / has_function_privilege('egi_writer','editorial.read_geographic_item_details(uuid,uuid,uuid)','EXECUTE')::int;
SELECT 1 / (NOT has_function_privilege('public','editorial.read_geographic_item_details(uuid,uuid,uuid)','EXECUTE'))::int;
SELECT 1 / (prosecdef AND proconfig @> ARRAY['search_path=pg_catalog, pg_temp'])::int
 FROM pg_proc WHERE oid='editorial.read_geographic_item_details(uuid,uuid,uuid)'::regprocedure;
