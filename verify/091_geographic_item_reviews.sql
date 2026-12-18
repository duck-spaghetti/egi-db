SELECT decision_id,preparation_id,item_id,input_version_id,output_version_id,receipt,geography
 FROM editorial.geographic_applications WHERE false;
SELECT 1 / (NOT has_table_privilege('egi_writer','editorial.geographic_applications','INSERT'))::int;
SELECT 1 / (NOT has_function_privilege('egi_writer','editorial.geographic_root_decide(uuid,jsonb,jsonb,jsonb,uuid)','EXECUTE'))::int;
SELECT 1 / (NOT has_function_privilege('public','editorial.decide_geographic_review(uuid,jsonb,jsonb,jsonb,uuid)','EXECUTE'))::int;
SELECT 1 / (NOT has_function_privilege('public','editorial.geographic_civic_evidence(uuid,uuid,text,text,text)','EXECUTE'))::int;
SELECT 1 / (EXISTS(SELECT FROM pg_trigger WHERE tgrelid='editorial.geographic_applications'::regclass
 AND tgname='geographic_applications_immutable' AND NOT tgisinternal))::int;
SELECT 1 / (EXISTS(SELECT FROM pg_constraint WHERE conrelid='editorial.geographic_reviews'::regclass
 AND conname='geographic_subject_kind' AND convalidated))::int;
