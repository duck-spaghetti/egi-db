BEGIN;
SELECT acquisition_id,released_at FROM evidence_archive.uses WHERE false;
SELECT 1 / has_function_privilege('egi_archive_writer','evidence_archive.retention_plan()','EXECUTE')::int;
ROLLBACK;
