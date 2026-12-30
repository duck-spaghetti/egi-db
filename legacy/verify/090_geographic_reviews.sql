SELECT review_id,preparation_id,item_id,expected_heads,request_hash FROM editorial.geographic_reviews WHERE false;
SELECT observation_id,review_id,generation,payload FROM editorial.geographic_observations WHERE false;
SELECT decision_id,review_id,location_revision_id,verification_id FROM editorial.geographic_decisions WHERE false;
SELECT 1 / (NOT has_function_privilege('public','editorial.start_geographic_review(jsonb,uuid,uuid,jsonb,jsonb,jsonb,uuid)','EXECUTE'))::int;
SELECT 1 / (NOT has_table_privilege('egi_writer','editorial.geographic_observations','INSERT'))::int;
SELECT 1 / (NOT has_function_privilege('egi_writer','editorial.geographic_projection(uuid,uuid,uuid)','EXECUTE'))::int;
SELECT 1 / (NOT has_function_privilege('public','editorial.decide_geographic_review(uuid,jsonb,jsonb,jsonb,uuid)','EXECUTE'))::int;
SELECT 1 / (count(*)=3)::int FROM pg_trigger WHERE tgname IN
 ('geographic_reviews_immutable','geographic_observations_immutable','geographic_decisions_immutable') AND NOT tgisinternal;
