BEGIN;
SELECT 'editorial.list_preparation_item_versions(uuid,uuid,integer,integer)'::regprocedure;
SELECT 1 / (NOT has_table_privilege('egi_writer','editorial.preparation_recovery_previews','INSERT'))::integer;
SELECT 'editorial.preparation_history_geography(uuid,uuid,uuid,uuid)'::regprocedure;
SELECT 1 / (NOT has_function_privilege('egi_writer','editorial.preparation_history_geography(uuid,uuid,uuid,uuid)','EXECUTE'))::integer;
SELECT 1 / (NOT has_function_privilege('egi_writer','editorial.preparation_recovery_geography_current(uuid,uuid,jsonb)','EXECUTE'))::integer;
ROLLBACK;
