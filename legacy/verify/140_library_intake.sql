BEGIN;
SELECT 1 / (to_regclass('editorial.library_workspaces') IS NOT NULL)::int;
SELECT 1 / (NOT has_function_privilege('egi_writer','editorial.library_intake(uuid,text,jsonb,uuid,bytea,jsonb,jsonb)','EXECUTE'))::int;
SELECT 1 / has_function_privilege('egi_library_operator','editorial.library_intake(uuid,text,jsonb,uuid,bytea,jsonb,jsonb)','EXECUTE')::int;
SELECT 1 / (NOT has_table_privilege('egi_library_operator','editorial.library_intake_context','INSERT'))::int;
ROLLBACK;
