BEGIN;
DROP FUNCTION editorial.catalogue_record;
DROP VIEW editorial.catalogue_queue, editorial.catalogue_heads;
DROP TABLE editorial.catalogue_events, editorial.catalogue_findings, editorial.catalogue_versions,
 editorial.catalogue_cards, editorial.catalogue_captures, editorial.catalogue_archives;
DROP FUNCTION editorial.catalogue_fields;
COMMIT;
