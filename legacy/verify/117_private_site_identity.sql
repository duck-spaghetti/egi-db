BEGIN;
SELECT 1/CASE WHEN to_regprocedure('editorial.commit_sites_before_owned_identity(uuid,uuid,uuid,jsonb,jsonb,text,uuid)') IS NOT NULL
 AND NOT has_function_privilege('egi_writer','editorial.normalise_private_sites(uuid,jsonb)','EXECUTE')
 AND NOT has_function_privilege('egi_writer','editorial.commit_preparation_sites(uuid,uuid,uuid,jsonb,jsonb,text,uuid)','EXECUTE')
 AND NOT has_function_privilege('egi_writer','editorial.commit_sites_before_owned_identity(uuid,uuid,uuid,jsonb,jsonb,text,uuid)','EXECUTE') THEN 1 ELSE 0 END;
ROLLBACK;
