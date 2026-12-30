BEGIN;
SELECT 1 / CASE WHEN count(*)=2 THEN 1 ELSE 0 END FROM pg_roles WHERE rolname IN ('egi_catalog_reader','egi_catalog_writer');
SELECT 1 / CASE WHEN public.ST_SRID(public.ST_Transform(public.ST_SetSRID(public.ST_MakePoint(12.5,41.9),6706),7792))=7792 THEN 1 ELSE 0 END;
SELECT 1 / CASE WHEN has_function_privilege('egi_catalog_writer','address_catalog.activate(uuid,uuid)','EXECUTE')
 AND NOT has_function_privilege('egi_catalog_reader','address_catalog.activate(uuid,uuid)','EXECUTE')
 AND NOT has_table_privilege('egi_catalog_writer','address_catalog.streets','INSERT') THEN 1 ELSE 0 END;
SELECT snapshot_id FROM address_catalog.active WHERE false;
ROLLBACK;
