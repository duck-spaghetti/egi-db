BEGIN;
DROP FUNCTION editorial.resolve_catalogue_job, editorial.fork_address;
DROP TABLE editorial.catalogue_jobs;
COMMIT;
