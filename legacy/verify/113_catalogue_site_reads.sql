BEGIN;
SELECT 1/CASE WHEN to_regprocedure('editorial.catalogue_owned_sites(text,uuid,uuid,uuid,text)') IS NOT NULL AND NOT has_function_privilege('egi_writer','editorial.catalogue_owned_sites(text,uuid,uuid,uuid,text)','EXECUTE') THEN 1 ELSE 0 END;
ROLLBACK;
