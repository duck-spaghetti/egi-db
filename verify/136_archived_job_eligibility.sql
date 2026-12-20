BEGIN;
SELECT 'preparation.prepare_archived_input(uuid,uuid,bytea)'::regprocedure;
SELECT 'preparation.request_archived_interpretation(uuid,uuid,text,uuid,bytea)'::regprocedure;
SELECT 1 / (NOT has_table_privilege('egi_editorial','preparation.archive_job_policy','INSERT'))::int;
SELECT 1 / (NOT has_function_privilege('egi_preparation_worker','preparation.claim_job_before_archive(uuid)','EXECUTE'))::int;
SELECT 1 / has_function_privilege('egi_preparation_worker','preparation.claim_job(uuid)','EXECUTE')::int;
ROLLBACK;
