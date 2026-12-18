BEGIN;
DROP FUNCTION editorial.catalogue_map_check(text,uuid,jsonb);
DROP FUNCTION editorial.catalogue_map_header(text,uuid,jsonb,text);
DROP FUNCTION editorial.catalogue_map_rows(text,uuid,jsonb,text);
DROP FUNCTION editorial.catalogue_map_root_sites(uuid,jsonb);
DROP FUNCTION editorial.catalogue_map_geography(jsonb,boolean);
UPDATE editorial.catalogue_read_revisions SET data_revision=data_revision+1;
COMMIT;
