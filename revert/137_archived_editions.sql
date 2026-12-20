BEGIN;
DO $$ BEGIN IF EXISTS(SELECT FROM preparation.archive_links WHERE edition_member_id IS NOT NULL) THEN
 RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='archive_editions_populated'; END IF; END $$;
DROP FUNCTION preparation.read_archived_delivery(uuid,uuid);
DROP FUNCTION preparation.register_archived_edition(uuid,uuid,jsonb,bytea,jsonb),
 preparation.read_edition_member(uuid,uuid),preparation.resolve_edition_fact(uuid,uuid,integer,jsonb);
ALTER FUNCTION preparation.read_edition_member_legacy(uuid,uuid) RENAME TO read_edition_member;
ALTER FUNCTION preparation.resolve_edition_fact_legacy(uuid,uuid,integer,jsonb) RENAME TO resolve_edition_fact;
ALTER TABLE preparation.edition_records DROP COLUMN parsed_value;
ALTER TABLE preparation.archive_links DROP COLUMN edition_member_id;
COMMIT;
