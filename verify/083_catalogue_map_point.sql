BEGIN;
SELECT 1 / CASE WHEN has_function_privilege('egi_catalog_reader',
 'address_catalog.map_address(text,text,uuid,boolean)','EXECUTE') AND NOT has_function_privilege(
 'egi_catalog_writer','address_catalog.map_address(text,text,uuid,boolean)','EXECUTE') THEN 1 ELSE 0 END;
ROLLBACK;
