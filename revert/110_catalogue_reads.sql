-- Revert egi_database:110_catalogue_reads
BEGIN;
DROP FUNCTION editorial.catalogue_detail(text,uuid,uuid,jsonb,text);
DROP FUNCTION editorial.catalogue_facets(text,uuid,jsonb,jsonb,text);
DROP FUNCTION editorial.catalogue_taxonomy(text,uuid,jsonb,text);
DROP FUNCTION editorial.catalogue_page(text,uuid,jsonb,jsonb,integer,integer,text);
DROP FUNCTION editorial.catalogue_summary(jsonb,jsonb);
DROP FUNCTION editorial.catalogue_safe_geography(jsonb,uuid);
DROP FUNCTION editorial.catalogue_matches(jsonb,jsonb);
DROP FUNCTION editorial.catalogue_rows(text,uuid,text);
DROP FUNCTION editorial.catalogue_active_proposals(uuid,text);
DROP FUNCTION editorial.catalogue_categories(jsonb,jsonb);
DROP FUNCTION editorial.catalogue_filter(jsonb);
DROP FUNCTION editorial.check_catalogue_snapshot(jsonb,jsonb);
DROP FUNCTION editorial.catalogue_snapshot(text,uuid);
DROP FUNCTION editorial.catalogue_geo_revision();
DO $$ DECLARE relation regclass; BEGIN
 FOR relation IN SELECT tgrelid::regclass FROM pg_trigger WHERE tgfoid='editorial.bump_catalogue_read_revision()'::regprocedure LOOP
  EXECUTE format('DROP TRIGGER catalogue_read_revision ON %s',relation);
 END LOOP;
END $$;
DROP FUNCTION editorial.bump_catalogue_read_revision();
DROP INDEX editorial.catalogue_findings_owned_run;
DROP TABLE editorial.catalogue_read_revisions;
COMMIT;
