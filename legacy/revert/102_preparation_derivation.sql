-- Revert egi_database:102_preparation_derivation
BEGIN;
DO $$ BEGIN
 IF EXISTS(SELECT FROM editorial.preparation_derivations) OR EXISTS(SELECT FROM editorial.preparation_work_versions) THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='preparation_derivations_not_empty'; END IF;
END $$;
DROP FUNCTION editorial.preparation_descriptor(uuid);
ALTER FUNCTION editorial.cm_preparation_descriptor(uuid) RENAME TO preparation_descriptor;
GRANT EXECUTE ON FUNCTION editorial.preparation_descriptor(uuid) TO egi_writer;
DROP FUNCTION editorial.write_preparation_geography(uuid,uuid,uuid,jsonb,uuid);
DROP FUNCTION editorial.resolve_preparation_item(uuid,uuid,uuid,text);
ALTER FUNCTION editorial.resolve_cm_preparation_item(uuid,uuid,uuid,text) RENAME TO resolve_preparation_item;
GRANT EXECUTE ON FUNCTION editorial.resolve_preparation_item(uuid,uuid,uuid,text) TO egi_writer;
DROP FUNCTION editorial.resolve_preparation_identity(uuid,uuid,uuid,uuid,uuid,text,uuid);
DROP FUNCTION editorial.save_preparation_work(uuid,uuid,uuid,jsonb,text,text,uuid);
DROP FUNCTION editorial.confirm_preparation_union(uuid,text,uuid);
DROP FUNCTION editorial.prepare_preparation_union(jsonb,text,uuid);
DROP FUNCTION editorial.read_preparation_union(uuid,integer,integer);
DROP FUNCTION editorial.list_preparation_items(uuid,integer,integer);
ALTER FUNCTION editorial.list_cm_preparation_items(uuid,integer,integer) RENAME TO list_preparation_items;
GRANT EXECUTE ON FUNCTION editorial.list_preparation_items(uuid,integer,integer) TO egi_writer;
DROP FUNCTION editorial.read_preparation_item(uuid,uuid,uuid);
ALTER FUNCTION editorial.read_cm_preparation_item(uuid,uuid,uuid) RENAME TO read_preparation_item;
GRANT EXECUTE ON FUNCTION editorial.read_preparation_item(uuid,uuid,uuid) TO egi_writer;
DROP TABLE editorial.preparation_identity_decisions;
DROP TABLE editorial.preparation_work_heads;
DROP TABLE editorial.preparation_work_versions;
DROP TABLE editorial.preparation_item_origins;
DROP TABLE editorial.preparation_lineage;
DROP TABLE editorial.preparation_derivation_inputs;
DROP TRIGGER derivation_identity ON editorial.preparation_derivations;
DROP TABLE editorial.preparation_derivations;
DROP FUNCTION editorial.derivation_identity_guard();
ALTER TABLE editorial.catalogue_versions DROP CONSTRAINT catalogue_key_revision;
COMMIT;
