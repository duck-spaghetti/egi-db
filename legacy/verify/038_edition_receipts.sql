BEGIN;
SELECT 1/has_function_privilege('egi_editorial','preparation.register_edition(uuid,uuid,jsonb,bytea[],jsonb)','EXECUTE')::int;
SELECT 1/(NOT has_table_privilege('egi_editorial','preparation.edition_members','SELECT'))::int;
ROLLBACK;
