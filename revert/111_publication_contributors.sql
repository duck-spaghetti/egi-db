BEGIN;
-- Permanent references cannot be silently discarded by reverting a populated migration.
DO $$ BEGIN IF EXISTS(SELECT FROM editorial.publication_contributors) THEN
 RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='publication_lineage_not_empty'; END IF; END $$;
DROP FUNCTION editorial.catalogue_contributors(uuid,uuid,jsonb,integer,integer);
DROP FUNCTION editorial.catalogue_rows(text,uuid,text);
ALTER FUNCTION editorial.catalogue_unfiltered_rows(text,uuid,text) RENAME TO catalogue_rows;
DROP FUNCTION editorial.catalogue_snapshot(text,uuid);
ALTER FUNCTION editorial.catalogue_base_snapshot(text,uuid) RENAME TO catalogue_snapshot;
GRANT EXECUTE ON FUNCTION editorial.catalogue_snapshot(text,uuid) TO egi_writer;
DROP FUNCTION editorial.record_publication_contributor(uuid,uuid,uuid,uuid,uuid,uuid);
DROP TABLE editorial.publication_contributors;
COMMIT;
