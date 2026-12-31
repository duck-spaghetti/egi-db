-- EGI-224: Separate immutable source releases from reproducible derived builds.
BEGIN;
ALTER TABLE address_catalog.snapshots DROP CONSTRAINT snapshots_release_date_key;
ALTER TABLE address_catalog.snapshots
 ADD COLUMN mapping_version text NOT NULL DEFAULT 'legacy/1',
 ADD COLUMN normalization_version text NOT NULL DEFAULT 'source/0',
 ADD COLUMN build_key text,
 ADD COLUMN output_hashes jsonb NOT NULL DEFAULT '{}';
ALTER TABLE address_catalog.streets ADD COLUMN display_name text
 CHECK(display_name IS NULL OR length(btrim(display_name)) BETWEEN 1 AND 200);

CREATE FUNCTION address_catalog.build_key(publication date, street_hash text, access_hash text,
 mapping text, normalization text) RETURNS text
LANGUAGE sql IMMUTABLE STRICT SET search_path=pg_catalog,pg_temp AS $$
 SELECT encode(sha256(convert_to(array_to_json(ARRAY[publication::text,street_hash,access_hash,
  mapping,normalization])::text,'UTF8')),'hex')
$$;
UPDATE address_catalog.snapshots SET build_key=address_catalog.build_key(release_date,
 street_receipt->>'sha256',access_receipt->>'sha256',mapping_version,normalization_version);
ALTER TABLE address_catalog.snapshots ADD CONSTRAINT catalogue_build_unique UNIQUE(build_key);
CREATE UNIQUE INDEX catalogue_legacy_release ON address_catalog.snapshots(release_date)
 WHERE mapping_version='legacy/1';

ALTER FUNCTION address_catalog.begin_snapshot(date,jsonb,jsonb,bigint,bigint) RENAME TO begin_snapshot_legacy;
CREATE FUNCTION address_catalog.begin_build(publication date, street_source jsonb, access_source jsonb,
 street_count bigint, access_count bigint, mapping text, normalization text, outputs jsonb) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE prior address_catalog.snapshots; identifier uuid; key text;
BEGIN
 PERFORM address_catalog.check_receipt(street_source,publication);
 PERFORM address_catalog.check_receipt(access_source,publication);
 IF street_count IS NULL OR street_count<=0 OR access_count IS NULL OR access_count<0 OR
    mapping IS NULL OR mapping !~ '^[A-Za-z0-9._/-]{1,80}$' OR
    normalization IS NULL OR normalization !~ '^[A-Za-z0-9._/-]{1,80}$' OR
    outputs IS NULL OR jsonb_typeof(outputs)<>'object' OR
    (mapping<>'legacy/1' AND (NOT outputs ?& ARRAY['streets','accesses'] OR
     coalesce(outputs->>'streets','') !~ '^[0-9a-f]{64}$' OR
     coalesce(outputs->>'accesses','') !~ '^[0-9a-f]{64}$' OR
     outputs - 'streets' - 'accesses' <> '{}')) OR
    (mapping='legacy/1' AND (normalization<>'source/0' OR outputs<>'{}')) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_catalogue_build';
 END IF;
 PERFORM pg_advisory_xact_lock(217,1);
 IF EXISTS(SELECT FROM address_catalog.snapshots WHERE release_date=publication AND
   (street_receipt->>'sha256' IS DISTINCT FROM street_source->>'sha256' OR
    access_receipt->>'sha256' IS DISTINCT FROM access_source->>'sha256')) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='catalogue_release_conflict';
 END IF;
 key:=address_catalog.build_key(publication,street_source->>'sha256',access_source->>'sha256',mapping,normalization);
 SELECT * INTO prior FROM address_catalog.snapshots WHERE build_key=key;
 IF FOUND THEN
  IF prior.expected_streets<>street_count OR prior.expected_accesses<>access_count OR prior.output_hashes<>outputs THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='catalogue_build_conflict';
  END IF;
  RETURN jsonb_build_object('snapshot_id',prior.snapshot_id,'sealed',prior.sealed,'reused',true,'build_key',key);
 END IF;
 INSERT INTO address_catalog.snapshots(release_date,street_receipt,access_receipt,expected_streets,
  expected_accesses,mapping_version,normalization_version,build_key,output_hashes)
 VALUES(publication,street_source,access_source,street_count,access_count,mapping,normalization,key,outputs)
 RETURNING snapshot_id INTO identifier;
 RETURN jsonb_build_object('snapshot_id',identifier,'sealed',false,'reused',false,'build_key',key);
END $$;

CREATE FUNCTION address_catalog.begin_snapshot(publication date, street_source jsonb, access_source jsonb,
 street_count bigint, access_count bigint) RETURNS jsonb
LANGUAGE sql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
 SELECT address_catalog.begin_build(publication,street_source,access_source,street_count,access_count,
  'legacy/1','source/0','{}')
$$;

ALTER FUNCTION address_catalog.load_streets(uuid,jsonb) RENAME TO load_streets_legacy;
CREATE FUNCTION address_catalog.load_streets(identifier uuid, rows jsonb) RETURNS bigint
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE affected bigint; derived boolean;
BEGIN
 PERFORM address_catalog.require_staging(identifier);
 SELECT mapping_version<>'legacy/1' INTO derived FROM address_catalog.snapshots WHERE snapshot_id=identifier;
 IF derived AND (jsonb_typeof(rows) IS DISTINCT FROM 'array' OR EXISTS(
  SELECT FROM jsonb_array_elements(rows) r WHERE jsonb_typeof(r->'display_name') IS DISTINCT FROM 'string'
   OR length(btrim(r->>'display_name')) NOT BETWEEN 1 AND 200)) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_catalogue_display_name';
 END IF;
 affected:=address_catalog.load_streets_legacy(identifier,rows);
 UPDATE address_catalog.streets s SET display_name=r.display_name
 FROM jsonb_to_recordset(rows) AS r(street_id text,display_name text)
 WHERE s.snapshot_id=identifier AND s.street_id=r.street_id;
 RETURN affected;
END $$;

ALTER FUNCTION address_catalog.status() RENAME TO status_legacy;
CREATE FUNCTION address_catalog.status() RETURNS jsonb
LANGUAGE sql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
 SELECT address_catalog.status_legacy() || coalesce((SELECT jsonb_build_object(
  'build_key',s.build_key,'mapping_version',s.mapping_version,'normalization_version',s.normalization_version,
  'source_hashes',jsonb_build_object('streets',s.street_receipt->>'sha256','accesses',s.access_receipt->>'sha256'),
  'output_hashes',s.output_hashes) FROM address_catalog.active a JOIN address_catalog.snapshots s USING(snapshot_id)),'{}')
$$;

-- Preserve source response fields; decorate only with server-owned derived display values.
ALTER FUNCTION address_catalog.address(text,text,uuid,boolean) RENAME TO address_source;
CREATE FUNCTION address_catalog.address(street text, civic text DEFAULT NULL, snapshot uuid DEFAULT NULL,
 allow_approximate_coordinates boolean DEFAULT false) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE result jsonb; display text; rendered text; address jsonb;
BEGIN
 result:=address_catalog.address_source(street,civic,snapshot,allow_approximate_coordinates);
 SELECT coalesce(display_name,name) INTO display FROM address_catalog.streets
 WHERE snapshot_id=(result->>'snapshot_id')::uuid AND street_id=street;
 address:=result->'address';
 rendered:=display||CASE WHEN address->>'civic' IS NOT NULL THEN ' '||(address->>'civic') ELSE '' END||', Roma';
 RETURN result||jsonb_build_object('display_label',rendered,'display_address',
  address||jsonb_build_object('street',display,'formatted_address',rendered));
END $$;

-- A type is a source token; store its readable spelling at preparation, rather than formatting in JS.
-- Existing suggest invokes the decorated address function for every street/civic result.
REVOKE ALL ON FUNCTION address_catalog.begin_snapshot_legacy(date,jsonb,jsonb,bigint,bigint),
 address_catalog.load_streets_legacy(uuid,jsonb),address_catalog.status_legacy(),
 address_catalog.address_source(text,text,uuid,boolean) FROM PUBLIC,egi_catalog_reader,egi_catalog_writer;
REVOKE ALL ON ALL FUNCTIONS IN SCHEMA address_catalog FROM PUBLIC;
GRANT EXECUTE ON FUNCTION address_catalog.begin_snapshot(date,jsonb,jsonb,bigint,bigint),
 address_catalog.begin_build(date,jsonb,jsonb,bigint,bigint,text,text,jsonb),
 address_catalog.load_streets(uuid,jsonb) TO egi_catalog_writer;
GRANT EXECUTE ON FUNCTION address_catalog.status() TO egi_catalog_reader,egi_catalog_writer;
GRANT EXECUTE ON FUNCTION address_catalog.address(text,text,uuid,boolean) TO egi_catalog_reader;
COMMIT;
