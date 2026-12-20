BEGIN;
SELECT 'preparation.save_archived_items(uuid,jsonb,uuid,jsonb)'::regprocedure;
SELECT 1 / (NOT has_function_privilege('egi_editorial','preparation.verified_input_bytes(preparation.inputs)','EXECUTE'))::int;
ROLLBACK;
