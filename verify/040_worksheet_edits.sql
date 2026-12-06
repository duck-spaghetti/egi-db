BEGIN;
SELECT 1/has_function_privilege('egi_editorial','preparation.apply_remap(uuid,uuid,jsonb,jsonb,uuid)','EXECUTE')::int;
SELECT 1/(NOT has_table_privilege('egi_editorial','preparation.worksheet_versions','SELECT'))::int;
SELECT 1/(NOT has_function_privilege('egi_intake','preparation.read_worksheet(uuid,integer,integer)','EXECUTE'))::int;
SELECT 1/has_function_privilege('egi_preparation_worker','preparation.claim_worksheet_analysis()','EXECUTE')::int;
SELECT 1/(NOT has_function_privilege('egi_preparation_worker','preparation.read_worksheet_analysis(uuid,uuid,jsonb)','EXECUTE'))::int;
ROLLBACK;
