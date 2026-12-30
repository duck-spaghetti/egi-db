SELECT job,source_key,stage FROM editorial.catalogue_jobs WHERE false;
SELECT 1 / (NOT has_function_privilege('public','editorial.fork_address(text,integer,text)','EXECUTE'))::int;
SELECT 1 / (NOT has_function_privilege('public','editorial.resolve_catalogue_job(uuid,double precision,double precision,text)','EXECUTE'))::int;
SELECT 1 / (EXISTS(SELECT FROM pg_index WHERE indexrelid='editorial.catalogue_one_pending'::regclass AND indisunique AND indisvalid AND indpred IS NOT NULL))::int;
