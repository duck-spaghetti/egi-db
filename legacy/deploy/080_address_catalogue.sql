-- EGI-217: Attributable, isolated ANNCSU releases; sync is the only writer.
BEGIN;
CREATE SCHEMA address_catalog;
REVOKE ALL ON SCHEMA address_catalog FROM PUBLIC;
DO $$ BEGIN
 IF NOT EXISTS(SELECT FROM pg_roles WHERE rolname='egi_catalog_writer') THEN CREATE ROLE egi_catalog_writer NOLOGIN; END IF;
 IF NOT EXISTS(SELECT FROM pg_roles WHERE rolname='egi_catalog_reader') THEN CREATE ROLE egi_catalog_reader NOLOGIN; END IF;
END $$;

CREATE TABLE address_catalog.snapshots (
 snapshot_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 release_date date NOT NULL UNIQUE,
 street_receipt jsonb NOT NULL,
 access_receipt jsonb NOT NULL,
 expected_streets bigint NOT NULL CHECK(expected_streets>0),
 expected_accesses bigint NOT NULL CHECK(expected_accesses>=0),
 sealed boolean NOT NULL DEFAULT false,
 created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 sealed_at timestamptz
);
CREATE TABLE address_catalog.streets (
 snapshot_id uuid NOT NULL REFERENCES address_catalog.snapshots,
 street_id text NOT NULL CHECK(street_id ~ '^[0-9]{1,10}$'),
 municipality_code text NOT NULL CHECK(municipality_code='058091'),
 name text NOT NULL CHECK(length(btrim(name)) BETWEEN 1 AND 150),
 declared_accesses bigint NOT NULL CHECK(declared_accesses>=0),
 source_fields jsonb NOT NULL DEFAULT '{}' CHECK(jsonb_typeof(source_fields)='object'),
 representative_access_id text,
 PRIMARY KEY(snapshot_id,street_id)
);
CREATE TABLE address_catalog.accesses (
 snapshot_id uuid NOT NULL,
 access_id text NOT NULL CHECK(access_id ~ '^[0-9]{1,15}$'),
 street_id text NOT NULL,
 civic text NOT NULL CHECK(length(civic)<=5),
 exponent text NOT NULL DEFAULT '' CHECK(length(exponent)<=15),
 specificity text NOT NULL DEFAULT '' CHECK(length(specificity)<=5),
 metric text NOT NULL DEFAULT '' CHECK(length(metric)<=6),
 snc text NOT NULL DEFAULT '' CHECK(length(snc)<=5),
 longitude double precision,
 latitude double precision,
 method text NOT NULL DEFAULT '' CHECK(method IN ('','1','2','3','4','5')),
 source_fields jsonb NOT NULL DEFAULT '{}' CHECK(jsonb_typeof(source_fields)='object'),
 point_m public.geometry(Point,7792),
 PRIMARY KEY(snapshot_id,access_id),
 FOREIGN KEY(snapshot_id,street_id) REFERENCES address_catalog.streets,
 UNIQUE(snapshot_id,street_id,civic,exponent,specificity,metric,snc),
 CHECK(civic<>'' OR metric<>'' OR snc<>''),
 CHECK((longitude IS NULL AND latitude IS NULL) OR
       (longitude IS NOT NULL AND latitude IS NOT NULL AND longitude BETWEEN 11.9 AND 13
        AND latitude BETWEEN 41.5 AND 42.3 AND method<>''))
);
CREATE INDEX catalog_access_street ON address_catalog.accesses(snapshot_id,street_id);
CREATE INDEX catalog_access_point ON address_catalog.accesses USING gist(point_m) WHERE point_m IS NOT NULL;
ALTER TABLE address_catalog.streets ADD CONSTRAINT representative_access_fk
 FOREIGN KEY(snapshot_id,representative_access_id) REFERENCES address_catalog.accesses(snapshot_id,access_id);
CREATE TABLE address_catalog.active (
 singleton boolean PRIMARY KEY DEFAULT true CHECK(singleton),
 snapshot_id uuid NOT NULL REFERENCES address_catalog.snapshots
);

CREATE FUNCTION address_catalog.check_receipt(receipt jsonb, publication date) RETURNS void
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

CREATE FUNCTION address_catalog.begin_snapshot(publication date, street_source jsonb, access_source jsonb,
 street_count bigint, access_count bigint) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE prior address_catalog.snapshots; identifier uuid;
BEGIN
 PERFORM address_catalog.check_receipt(street_source,publication);
 PERFORM address_catalog.check_receipt(access_source,publication);
 IF street_count IS NULL OR street_count<=0 OR access_count IS NULL OR access_count<0 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_catalogue_counts';
 END IF;
 PERFORM pg_advisory_xact_lock(217,1);
 SELECT * INTO prior FROM address_catalog.snapshots WHERE release_date=publication;
 IF FOUND THEN
  IF prior.street_receipt->>'sha256' IS DISTINCT FROM street_source->>'sha256' OR
     prior.access_receipt->>'sha256' IS DISTINCT FROM access_source->>'sha256' OR
     prior.expected_streets<>street_count OR prior.expected_accesses<>access_count THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='catalogue_release_conflict';
  END IF;
  RETURN jsonb_build_object('snapshot_id',prior.snapshot_id,'sealed',prior.sealed,'reused',true);
 END IF;
 INSERT INTO address_catalog.snapshots(release_date,street_receipt,access_receipt,expected_streets,expected_accesses)
 VALUES(publication,street_source,access_source,street_count,access_count) RETURNING snapshot_id INTO identifier;
 RETURN jsonb_build_object('snapshot_id',identifier,'sealed',false,'reused',false);
END $$;

CREATE FUNCTION address_catalog.require_staging(identifier uuid) RETURNS void
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE immutable boolean;
BEGIN
 SELECT sealed INTO immutable FROM address_catalog.snapshots WHERE snapshot_id=identifier FOR UPDATE;
 IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='catalogue_snapshot_missing'; END IF;
 IF immutable THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='catalogue_snapshot_sealed'; END IF;
END $$;

CREATE FUNCTION address_catalog.load_streets(identifier uuid, rows jsonb) RETURNS bigint
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE affected bigint;
BEGIN
 PERFORM address_catalog.require_staging(identifier);
 IF jsonb_typeof(rows) IS DISTINCT FROM 'array' OR jsonb_array_length(rows) NOT BETWEEN 1 AND 10000 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_catalogue_batch';
 END IF;
 INSERT INTO address_catalog.streets(snapshot_id,street_id,municipality_code,name,declared_accesses,source_fields)
 SELECT identifier,r.street_id,r.municipality_code,r.name,r.declared_accesses,coalesce(r.source_fields,'{}')
 FROM jsonb_to_recordset(rows) AS r(street_id text,municipality_code text,name text,declared_accesses bigint,source_fields jsonb);
 GET DIAGNOSTICS affected=ROW_COUNT;
 RETURN affected;
END $$;

CREATE FUNCTION address_catalog.load_accesses(identifier uuid, rows jsonb) RETURNS bigint
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE affected bigint;
BEGIN
 PERFORM address_catalog.require_staging(identifier);
 IF jsonb_typeof(rows) IS DISTINCT FROM 'array' OR jsonb_array_length(rows) NOT BETWEEN 1 AND 10000 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_catalogue_batch';
 END IF;
 INSERT INTO address_catalog.accesses(snapshot_id,access_id,street_id,civic,exponent,specificity,metric,snc,
  longitude,latitude,method,source_fields)
 SELECT identifier,r.access_id,r.street_id,r.civic,coalesce(r.exponent,''),coalesce(r.specificity,''),coalesce(r.metric,''),
  coalesce(r.snc,''),r.longitude,r.latitude,coalesce(r.method,''),coalesce(r.source_fields,'{}')
 FROM jsonb_to_recordset(rows) AS r(access_id text,street_id text,civic text,exponent text,specificity text,
  metric text,snc text,longitude double precision,latitude double precision,method text,source_fields jsonb);
 GET DIAGNOSTICS affected=ROW_COUNT;
 RETURN affected;
END $$;

CREATE FUNCTION address_catalog.status() RETURNS jsonb
LANGUAGE sql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
 SELECT coalesce((SELECT jsonb_build_object('snapshot_id',s.snapshot_id,'release_date',s.release_date,
  'street_count',s.expected_streets,'access_count',s.expected_accesses,'provider','ANNCSU',
  'attribution','ANNCSU / Agenzia delle Entrate / Istat',
  'licence','CC BY 4.0','licence_url','https://creativecommons.org/licenses/by/4.0/',
  'source_url','https://www.anncsu.gov.it/it/consultazione-dellarchivio/open-data/index.html',
  'crs','EPSG:6706','calculation_crs','EPSG:7792')
 FROM address_catalog.active a JOIN address_catalog.snapshots s USING(snapshot_id)),
 jsonb_build_object('snapshot_id',NULL,'outcome','unavailable'))
$$;

CREATE FUNCTION address_catalog.activate(identifier uuid, expected_active uuid DEFAULT NULL) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE current_id uuid; candidate address_catalog.snapshots; street_total bigint; access_total bigint;
BEGIN
 PERFORM pg_advisory_xact_lock(217,1);
 SELECT snapshot_id INTO current_id FROM address_catalog.active;
 IF current_id=identifier THEN RETURN address_catalog.status(); END IF;
 IF current_id IS DISTINCT FROM expected_active THEN
  RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='catalogue_activation_changed';
 END IF;
 PERFORM address_catalog.require_staging(identifier);
 SELECT * INTO STRICT candidate FROM address_catalog.snapshots WHERE snapshot_id=identifier;
 IF EXISTS(SELECT FROM address_catalog.snapshots WHERE snapshot_id=current_id AND release_date>candidate.release_date) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='catalogue_downgrade_refused';
 END IF;
 SELECT count(*) INTO street_total FROM address_catalog.streets WHERE snapshot_id=identifier;
 SELECT count(*) INTO access_total FROM address_catalog.accesses WHERE snapshot_id=identifier;
 IF street_total<>candidate.expected_streets OR access_total<>candidate.expected_accesses OR
    EXISTS(SELECT FROM address_catalog.streets s LEFT JOIN address_catalog.accesses a
     ON (a.snapshot_id,a.street_id)=(s.snapshot_id,s.street_id)
     WHERE s.snapshot_id=identifier GROUP BY s.street_id,s.declared_accesses HAVING count(a.access_id)<>s.declared_accesses) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='catalogue_counts_mismatch';
 END IF;
 -- RDN2008 longitude=X, latitude=Y; EPSG formal axis order does not swap source fields.
 UPDATE address_catalog.accesses SET point_m=public.ST_Transform(
  public.ST_SetSRID(public.ST_MakePoint(longitude,latitude),6706),7792)
 WHERE snapshot_id=identifier AND longitude IS NOT NULL;
 -- Select an existing source access nearest the metric arithmetic mean; never a fabricated street entrance.
 WITH centres AS (
  SELECT street_id,public.ST_Centroid(public.ST_Collect(point_m)) AS centre FROM address_catalog.accesses
  WHERE snapshot_id=identifier AND point_m IS NOT NULL GROUP BY street_id
 ), representatives AS (
  SELECT DISTINCT ON(a.street_id) a.street_id,a.access_id FROM address_catalog.accesses a JOIN centres c USING(street_id)
  WHERE a.snapshot_id=identifier AND a.point_m IS NOT NULL
  ORDER BY a.street_id,public.ST_Distance(a.point_m,c.centre),a.access_id
 ) UPDATE address_catalog.streets s SET representative_access_id=r.access_id FROM representatives r
 WHERE s.snapshot_id=identifier AND s.street_id=r.street_id;
 UPDATE address_catalog.snapshots SET sealed=true,sealed_at=clock_timestamp() WHERE snapshot_id=identifier;
 INSERT INTO address_catalog.active VALUES(true,identifier)
 ON CONFLICT(singleton) DO UPDATE SET snapshot_id=EXCLUDED.snapshot_id;
 RETURN address_catalog.status();
END $$;

REVOKE ALL ON ALL TABLES IN SCHEMA address_catalog FROM PUBLIC,egi_catalog_writer,egi_catalog_reader;
REVOKE ALL ON ALL FUNCTIONS IN SCHEMA address_catalog FROM PUBLIC;
GRANT USAGE ON SCHEMA address_catalog TO egi_catalog_writer,egi_catalog_reader;
GRANT EXECUTE ON FUNCTION address_catalog.begin_snapshot(date,jsonb,jsonb,bigint,bigint),
 address_catalog.load_streets(uuid,jsonb),address_catalog.load_accesses(uuid,jsonb),address_catalog.activate(uuid,uuid)
 TO egi_catalog_writer;
GRANT EXECUTE ON FUNCTION address_catalog.status() TO egi_catalog_writer,egi_catalog_reader;
COMMENT ON SCHEMA address_catalog IS 'Public ANNCSU reference data, independent of canonical locations and verified registry.';
COMMIT;
