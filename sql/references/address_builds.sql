CREATE FUNCTION geo.split_civic(value text) RETURNS text[]
LANGUAGE sql IMMUTABLE STRICT SET search_path=pg_catalog,pg_temp AS $$
 SELECT regexp_match(btrim(value),'^(.+?)[ ,]+([0-9]+(?: */? *[[:alpha:]]+)?)\s*$')
$$;



CREATE FUNCTION geo.build_key(publication date, street_hash text, access_hash text,
 mapping text, normalization text) RETURNS text
LANGUAGE sql IMMUTABLE STRICT SET search_path=pg_catalog,pg_temp SET datestyle='ISO, YMD' AS $$
 SELECT encode(sha256(convert_to(array_to_json(ARRAY[publication::text,street_hash,access_hash,
  mapping,normalization])::text,'UTF8')),'hex')
$$;

CREATE FUNCTION geo.check_receipt(receipt jsonb, publication date) RETURNS void
LANGUAGE plpgsql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 IF jsonb_typeof(receipt) IS DISTINCT FROM 'object' OR publication IS NULL OR
    NOT receipt ?& ARRAY['url','sha256','bytes','retrieved_at','release_date'] OR
    coalesce(receipt->>'url','') !~ '^https://[^[:space:]]+$' OR
    coalesce(receipt->>'sha256','') !~ '^[0-9a-f]{64}$' OR
    coalesce(receipt->>'bytes','') !~ '^[1-9][0-9]{0,14}$' OR
    (receipt->>'release_date')::date IS DISTINCT FROM publication OR
    (receipt->>'retrieved_at')::timestamptz IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_catalogue_receipt';
 END IF;
END $$;

CREATE FUNCTION geo.begin_build(publication date, street_source jsonb, access_source jsonb,
 street_count bigint, access_count bigint, mapping text DEFAULT 'legacy/1',
 normalization text DEFAULT 'source/0', outputs jsonb DEFAULT '{}') RETURNS jsonb
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE prior geo.address_builds; identifier uuid; key text;
BEGIN
 PERFORM geo.check_receipt(street_source,publication);
 PERFORM geo.check_receipt(access_source,publication);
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
 IF EXISTS(SELECT FROM geo.address_builds WHERE release_date=publication AND
   (street_receipt->>'sha256' IS DISTINCT FROM street_source->>'sha256' OR
    access_receipt->>'sha256' IS DISTINCT FROM access_source->>'sha256')) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='catalogue_release_conflict';
 END IF;
 key:=geo.build_key(publication,street_source->>'sha256',access_source->>'sha256',mapping,normalization);
 SELECT * INTO prior FROM geo.address_builds WHERE build_key=key;
 IF FOUND THEN
  IF prior.expected_streets<>street_count OR prior.expected_accesses<>access_count OR prior.output_hashes<>outputs THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='catalogue_build_conflict';
  END IF;
  RETURN jsonb_build_object('snapshot_id',prior.snapshot_id,'sealed',prior.sealed,'reused',true,'build_key',key);
 END IF;
 INSERT INTO geo.address_builds(release_date,street_receipt,access_receipt,expected_streets,
  expected_accesses,mapping_version,normalization_version,build_key,output_hashes)
 VALUES(publication,street_source,access_source,street_count,access_count,mapping,normalization,key,outputs)
 RETURNING snapshot_id INTO identifier;
 RETURN jsonb_build_object('snapshot_id',identifier,'sealed',false,'reused',false,'build_key',key);
END $$;

CREATE FUNCTION geo.require_staging(identifier uuid) RETURNS void
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE immutable boolean;
BEGIN
 SELECT sealed INTO immutable FROM geo.address_builds WHERE snapshot_id=identifier FOR UPDATE;
 IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='catalogue_snapshot_missing'; END IF;
 IF immutable THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='catalogue_snapshot_sealed'; END IF;
END $$;

CREATE FUNCTION geo.load_streets(identifier uuid, rows jsonb) RETURNS bigint
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE affected bigint;
BEGIN
 PERFORM geo.require_staging(identifier);
 IF jsonb_typeof(rows) IS DISTINCT FROM 'array' OR jsonb_array_length(rows) NOT BETWEEN 1 AND 10000 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_catalogue_batch';
 END IF;
 IF EXISTS (SELECT FROM geo.address_builds WHERE snapshot_id=identifier AND mapping_version<>'legacy/1')
    AND EXISTS(SELECT FROM jsonb_array_elements(rows) r WHERE jsonb_typeof(r->'display_name') IS DISTINCT FROM 'string'
    OR length(btrim(r->>'display_name')) NOT BETWEEN 1 AND 200) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_catalogue_display_name';
 END IF;
 INSERT INTO geo.streets(snapshot_id,street_id,municipality_code,name,declared_accesses,source_fields,display_name)
 SELECT identifier,r.street_id,r.municipality_code,r.name,r.declared_accesses,coalesce(r.source_fields,'{}'),r.display_name
 FROM jsonb_to_recordset(rows) AS r(street_id text,municipality_code text,name text,declared_accesses bigint,source_fields jsonb,display_name text);
 GET DIAGNOSTICS affected=ROW_COUNT;
 RETURN affected;
END $$;

CREATE FUNCTION geo.load_accesses(identifier uuid, rows jsonb) RETURNS bigint
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE affected bigint;
BEGIN
 PERFORM geo.require_staging(identifier);
 IF jsonb_typeof(rows) IS DISTINCT FROM 'array' OR jsonb_array_length(rows) NOT BETWEEN 1 AND 10000 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_catalogue_batch';
 END IF;
 INSERT INTO geo.civic_numbers(snapshot_id,access_id,street_id,civic,exponent,specificity,metric,snc,
  longitude,latitude,method,source_fields)
 SELECT identifier,r.access_id,r.street_id,r.civic,coalesce(r.exponent,''),coalesce(r.specificity,''),coalesce(r.metric,''),
  coalesce(r.snc,''),r.longitude,r.latitude,coalesce(r.method,''),coalesce(r.source_fields,'{}')
 FROM jsonb_to_recordset(rows) AS r(access_id text,street_id text,civic text,exponent text,specificity text,
  metric text,snc text,longitude double precision,latitude double precision,method text,source_fields jsonb);
 GET DIAGNOSTICS affected=ROW_COUNT;
 RETURN affected;
END $$;

CREATE FUNCTION geo.status() RETURNS jsonb
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
 SELECT coalesce((SELECT jsonb_build_object('snapshot_id',s.snapshot_id,'release_date',s.release_date,
  'build_key',s.build_key,'mapping_version',s.mapping_version,'normalization_version',s.normalization_version,
  'source_hashes',jsonb_build_object('streets',s.street_receipt->>'sha256','accesses',s.access_receipt->>'sha256'),
  'output_hashes',s.output_hashes,'street_count',s.expected_streets,'access_count',s.expected_accesses,'provider','ANNCSU',
  'attribution','ANNCSU / Agenzia delle Entrate / Istat',
  'licence','CC BY 4.0','licence_url','https://creativecommons.org/licenses/by/4.0/',
  'source_url','https://www.anncsu.gov.it/it/consultazione-dellarchivio/open-data/index.html',
  'crs','EPSG:6706','calculation_crs','EPSG:7792')
 FROM geo.active_address_builds a JOIN geo.address_builds s USING(snapshot_id)),
 jsonb_build_object('snapshot_id',NULL,'outcome','unavailable'))
$$;
