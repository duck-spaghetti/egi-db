BEGIN;
ALTER FUNCTION address_catalog.build_key(date,text,text,text,text) RESET datestyle;
COMMIT;
