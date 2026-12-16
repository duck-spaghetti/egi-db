BEGIN;
SELECT archive,run,finding,source_key,decision FROM editorial.catalogue_queue WHERE false;
SELECT version,revision_id,receipt FROM editorial.catalogue_heads WHERE false;
ROLLBACK;
