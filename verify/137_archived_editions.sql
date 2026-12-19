BEGIN;
SELECT parsed_value FROM preparation.edition_records WHERE false;
SELECT 'preparation.register_archived_edition(uuid,uuid,jsonb,bytea,jsonb)'::regprocedure;
ROLLBACK;
