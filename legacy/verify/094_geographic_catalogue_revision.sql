SELECT 1 / (count(*)=1)::int FROM editorial.geographic_catalogue_clock;
SELECT 1 / (NOT has_table_privilege('egi_writer','editorial.geographic_catalogue_clock','SELECT,INSERT,UPDATE,DELETE'))::int;
SELECT 1 / has_function_privilege('egi_writer','editorial.geographic_catalogue_revision()','EXECUTE')::int;
SELECT 1 / (NOT has_function_privilege('public','editorial.geographic_catalogue_revision()','EXECUTE'))::int;
SELECT 1 / (NOT has_function_privilege('egi_writer','editorial.advance_geographic_catalogue_revision()','EXECUTE'))::int;
SELECT 1 / (prosecdef AND proconfig @> ARRAY['search_path=pg_catalog, pg_temp'])::int
 FROM pg_proc WHERE oid='editorial.geographic_catalogue_revision()'::regprocedure;
SELECT 1 / (count(*)=4)::int FROM pg_trigger WHERE NOT tgisinternal
 AND tgfoid='editorial.advance_geographic_catalogue_revision()'::regprocedure;
