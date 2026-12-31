BEGIN;
SELECT 1/CASE WHEN to_regprocedure('editorial.catalogue_released_alias(text,text,text,text)') IS NOT NULL AND NOT has_function_privilege('egi_writer','editorial.catalogue_released_alias(text,text,text,text)','EXECUTE') THEN 1 ELSE 0 END;
ROLLBACK;
