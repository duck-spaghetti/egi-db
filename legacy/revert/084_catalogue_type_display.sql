BEGIN;
DROP FUNCTION address_catalog.suggest(text,text,uuid,boolean,text);
ALTER FUNCTION address_catalog.suggest_source(text,text,uuid,boolean,text) RENAME TO suggest;
GRANT EXECUTE ON FUNCTION address_catalog.suggest(text,text,uuid,boolean,text) TO egi_catalog_reader;
COMMIT;
