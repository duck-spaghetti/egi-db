BEGIN;
SELECT archive,run,finding,source_key,decision FROM editorial.catalogue_queue WHERE false;
SELECT version,revision_id,receipt FROM editorial.catalogue_heads WHERE false;
ROLLBACK;
SELECT 1 / (NOT has_function_privilege('public','editorial.catalogue_record(text,integer,uuid,jsonb,uuid,text,jsonb)','EXECUTE'))::int;
SELECT 1 / (NOT has_function_privilege('public','editorial.catalogue_fields(jsonb)','EXECUTE'))::int;
