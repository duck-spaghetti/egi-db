SELECT purpose,activity_order FROM editorial.geographic_reviews WHERE false;
SELECT activity_order FROM editorial.geographic_decisions WHERE false;
SELECT 1 / (NOT has_sequence_privilege('egi_writer','editorial.geographic_activity_order','USAGE'))::int;
SELECT 1 / (NOT has_function_privilege('egi_writer','editorial.geographic_start_before_reaffirmation(jsonb,uuid,uuid,jsonb,jsonb,jsonb,uuid)','EXECUTE'))::int;
SELECT 1 / (NOT has_function_privilege('public','editorial.match_geographic_candidates(uuid,uuid,text,text,text,jsonb)','EXECUTE'))::int;
SELECT 1 / (NOT has_function_privilege('egi_writer','editorial.geographic_choice_projection(uuid,uuid,uuid)','EXECUTE'))::int;
SELECT 1 / (EXISTS(SELECT FROM pg_index WHERE indexrelid='editorial.geographic_doubt_root'::regclass AND indisvalid))::int;
