SELECT service_id,revision_id,version FROM api.published_catalogue_versions WHERE false;
SELECT 1 / (NOT has_function_privilege('public','editorial.publish_card(text,integer,uuid,uuid)','EXECUTE'))::int;
