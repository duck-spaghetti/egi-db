BEGIN;
SELECT 1 / has_function_privilege('egi_archive_writer','evidence_archive.begin_write(uuid,uuid,jsonb)','EXECUTE')::int;
SELECT 1 / (NOT has_function_privilege('egi_library_operator','evidence_archive.finish_write(uuid,jsonb,jsonb)','EXECUTE'))::int;
ROLLBACK;
