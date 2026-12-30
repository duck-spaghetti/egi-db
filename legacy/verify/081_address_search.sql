BEGIN;
SELECT 1 / CASE WHEN EXISTS(SELECT FROM pg_extension WHERE extname='pg_trgm') THEN 1 ELSE 0 END;
SELECT 1 / CASE WHEN address_catalog.search_key('V.le Marconi')='viale marconi'
 AND address_catalog.civic_key('12/A')=address_catalog.civic_key('12A')
 AND address_catalog.civic_key('12-A')<>address_catalog.civic_key('12A') THEN 1 ELSE 0 END;
SELECT 1 / CASE WHEN has_function_privilege('egi_catalog_reader','address_catalog.suggest(text,text,uuid,boolean,text)','EXECUTE')
 AND NOT has_function_privilege('egi_catalog_writer','address_catalog.suggest(text,text,uuid,boolean,text)','EXECUTE')
 AND NOT has_function_privilege('egi_catalog_reader','address_catalog.pin(uuid)','EXECUTE') THEN 1 ELSE 0 END;
SELECT 1 / CASE WHEN (SELECT count(*) FROM pg_class WHERE oid IN
 ('address_catalog.catalog_street_name_trgm'::regclass,'address_catalog.catalog_street_body_trgm'::regclass)
 AND reloptions @> ARRAY['fastupdate=off'])=2 THEN 1 ELSE 0 END;
SELECT search_name,search_body FROM address_catalog.streets WHERE false;
ROLLBACK;
