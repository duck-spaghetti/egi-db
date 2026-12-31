BEGIN;
SELECT 1 / CASE WHEN NOT has_function_privilege('egi_catalog_reader',
 'address_catalog.suggest_source(text,text,uuid,boolean,text)','EXECUTE') THEN 1 ELSE 0 END;
ROLLBACK;
