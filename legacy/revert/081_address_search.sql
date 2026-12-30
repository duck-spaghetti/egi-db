BEGIN;
DROP FUNCTION address_catalog.suggest(text,text,uuid,boolean,text),address_catalog.street_candidates(uuid,text),
 address_catalog.address(text,text,uuid,boolean),address_catalog.pin(uuid);
ALTER TABLE address_catalog.streets DROP COLUMN search_name,DROP COLUMN search_body;
ALTER TABLE address_catalog.accesses DROP COLUMN match_key,DROP COLUMN civic_number;
DROP FUNCTION address_catalog.civic_key(text),address_catalog.civic_label(text,text,text,text,text),
 address_catalog.split_civic(text),address_catalog.search_key(text);
-- pg_trgm is a shared extension and is deliberately retained for other modules.
COMMIT;
