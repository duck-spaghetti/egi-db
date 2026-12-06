BEGIN;
SELECT build_key,mapping_version,normalization_version,output_hashes FROM address_catalog.snapshots WHERE false;
SELECT display_name FROM address_catalog.streets WHERE false;
SELECT 1 / CASE WHEN has_function_privilege('egi_catalog_writer',
 'address_catalog.begin_build(date,jsonb,jsonb,bigint,bigint,text,text,jsonb)','EXECUTE')
 AND NOT has_function_privilege('egi_catalog_reader','address_catalog.address_source(text,text,uuid,boolean)','EXECUTE')
 THEN 1 ELSE 0 END;
ROLLBACK;
