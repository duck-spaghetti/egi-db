BEGIN;
DO $$ BEGIN
 IF EXISTS(SELECT FROM address_catalog.snapshots WHERE mapping_version<>'legacy/1') THEN
  RAISE EXCEPTION 'Retained derived catalogue builds prevent structural reversal';
 END IF;
END $$;
DROP FUNCTION address_catalog.address(text,text,uuid,boolean),address_catalog.status(),
 address_catalog.load_streets(uuid,jsonb),address_catalog.begin_snapshot(date,jsonb,jsonb,bigint,bigint),
 address_catalog.begin_build(date,jsonb,jsonb,bigint,bigint,text,text,jsonb);
ALTER FUNCTION address_catalog.address_source(text,text,uuid,boolean) RENAME TO address;
ALTER FUNCTION address_catalog.status_legacy() RENAME TO status;
ALTER FUNCTION address_catalog.load_streets_legacy(uuid,jsonb) RENAME TO load_streets;
ALTER FUNCTION address_catalog.begin_snapshot_legacy(date,jsonb,jsonb,bigint,bigint) RENAME TO begin_snapshot;
DROP INDEX address_catalog.catalogue_legacy_release;
ALTER TABLE address_catalog.streets DROP COLUMN display_name;
ALTER TABLE address_catalog.snapshots DROP COLUMN mapping_version,DROP COLUMN normalization_version,
 DROP COLUMN build_key,DROP COLUMN output_hashes;
ALTER TABLE address_catalog.snapshots ADD UNIQUE(release_date);
DROP FUNCTION address_catalog.build_key(date,text,text,text,text);
GRANT EXECUTE ON FUNCTION address_catalog.address(text,text,uuid,boolean) TO egi_catalog_reader;
GRANT EXECUTE ON FUNCTION address_catalog.status() TO egi_catalog_reader,egi_catalog_writer;
GRANT EXECUTE ON FUNCTION address_catalog.load_streets(uuid,jsonb),
 address_catalog.begin_snapshot(date,jsonb,jsonb,bigint,bigint) TO egi_catalog_writer;
COMMIT;
