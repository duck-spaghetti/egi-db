-- Deploy egi_catalogue:005_references
-- requires: 004_sources
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
CREATE SCHEMA geo AUTHORIZATION egi_core_owner;
CREATE SCHEMA taxonomy AUTHORIZATION egi_core_owner;
CREATE SCHEMA i18n AUTHORIZATION egi_core_owner;
SET LOCAL ROLE egi_core_owner;

COMMENT ON SCHEMA geo IS 'Territories, frozen ANNCSU reference builds and separately reviewed geocoding.';
COMMENT ON SCHEMA taxonomy IS 'Release-scoped terms, hierarchy, original mapping labels and reviewed assignments.';
COMMENT ON SCHEMA i18n IS 'Original texts, exact translations and review history independent of delivery languages.';

CREATE TABLE geo.territories (
    territory_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    code text NOT NULL UNIQUE CHECK(access.has_text(code)),
    head uuid NOT NULL
);
CREATE TABLE geo.territory_revisions (
    territory_id uuid NOT NULL REFERENCES geo.territories,
    revision_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    name text NOT NULL CHECK(access.has_text(name)),
    boundary public.geometry(MultiPolygon,4326),
    actor_id uuid NOT NULL REFERENCES access.actors,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (territory_id,revision_id),
    CHECK (boundary IS NULL OR (public.ST_IsValid(boundary) AND NOT public.ST_IsEmpty(boundary)
        AND public.ST_CoveredBy(boundary,public.ST_MakeEnvelope(-180,-90,180,90,4326))))
);
ALTER TABLE geo.territories ADD CONSTRAINT territory_head FOREIGN KEY (territory_id,head)
    REFERENCES geo.territory_revisions(territory_id,revision_id) DEFERRABLE INITIALLY DEFERRED;
ALTER TABLE access.automation_policies ADD CONSTRAINT automated_area
    FOREIGN KEY (territory_id) REFERENCES geo.territories;
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON geo.territory_revisions
    FOR EACH ROW EXECUTE FUNCTION access.immutable();

CREATE FUNCTION api.territory_save(p_code text,p_expected uuid,p_name text,p_boundary jsonb DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.actor(true); current_row geo.territories; revision uuid:=gen_random_uuid();
    geom public.geometry;
BEGIN
    IF access.member('egi_app_editor') THEN PERFORM access.require_admin(); END IF;
    PERFORM access.check_input(access.has_text(p_name) AND access.has_text(p_code),'invalid_territory');
    IF p_boundary IS NOT NULL THEN
        geom:=public.ST_Multi(public.ST_GeomFromGeoJSON(p_boundary));
        PERFORM access.check_input(public.ST_SRID(geom)=4326 AND public.ST_GeometryType(geom)='ST_MultiPolygon',
            'territory_polygon_required');
    END IF;
    PERFORM pg_advisory_xact_lock(hashtextextended(p_code,705));
    SELECT * INTO current_row FROM geo.territories WHERE code=p_code FOR UPDATE;
    PERFORM access.check_version(current_row.head IS NOT DISTINCT FROM p_expected);
    IF current_row.territory_id IS NULL THEN
        INSERT INTO geo.territories(code,head) VALUES(p_code,revision) RETURNING * INTO current_row;
        PERFORM access.open_scope('territory',current_row.territory_id,who,ARRAY['read','edit','manage','verify']);
    ELSE
        IF NOT access.member('egi_app_editor') THEN
            PERFORM access.need('territory',current_row.territory_id,'edit');
        END IF;
        UPDATE geo.territories SET head=revision WHERE territory_id=current_row.territory_id;
    END IF;
    INSERT INTO geo.territory_revisions(territory_id,revision_id,name,boundary,actor_id)
        VALUES(current_row.territory_id,revision,p_name,geom,who);
    RETURN jsonb_build_object('territory_id',current_row.territory_id,'revision_id',revision);
END $$;

CREATE FUNCTION api.territories() RETURNS TABLE(territory_id uuid,revision_id uuid,code text,name text)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM access.actor();
    RETURN QUERY SELECT t.territory_id,t.head,t.code,r.name FROM geo.territories t
        JOIN geo.territory_revisions r ON r.revision_id=t.head ORDER BY t.code;
END $$;

-- Preserve the ANNCSU normalization, source coordinates, interpolation bounds
-- and per-street count checks in a single installed definition per operation.
CREATE TABLE geo.address_builds (
 snapshot_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 dataset text NOT NULL DEFAULT 'anncsu-058091' CHECK(dataset='anncsu-058091'),
 release_date date NOT NULL,
 mapping_version text NOT NULL,
 normalization_version text NOT NULL,
 build_key text NOT NULL UNIQUE,
 output_hashes jsonb NOT NULL,
 street_receipt jsonb NOT NULL,
 access_receipt jsonb NOT NULL,
 expected_streets bigint NOT NULL CHECK(expected_streets>0),
 expected_accesses bigint NOT NULL CHECK(expected_accesses>=0),
 sealed boolean NOT NULL DEFAULT false,
 created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 sealed_at timestamptz
);
CREATE TABLE geo.streets (
 snapshot_id uuid NOT NULL REFERENCES geo.address_builds,
 street_id text NOT NULL CHECK(street_id ~ '^[0-9]{1,10}$'),
 municipality_code text NOT NULL CHECK(municipality_code='058091'),
 name text NOT NULL CHECK(length(btrim(name)) BETWEEN 1 AND 150),
 display_name text CHECK(display_name IS NULL OR length(btrim(display_name)) BETWEEN 1 AND 200),
 declared_accesses bigint NOT NULL CHECK(declared_accesses>=0),
 source_fields jsonb NOT NULL DEFAULT '{}' CHECK(jsonb_typeof(source_fields)='object'),
 representative_access_id text,
 PRIMARY KEY(snapshot_id,street_id)
);
CREATE TABLE geo.civic_numbers (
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
 FOREIGN KEY(snapshot_id,street_id) REFERENCES geo.streets,
 UNIQUE(snapshot_id,street_id,civic,exponent,specificity,metric,snc),
 CHECK(civic<>'' OR metric<>'' OR snc<>''),
 CHECK((longitude IS NULL AND latitude IS NULL) OR
       (longitude IS NOT NULL AND latitude IS NOT NULL AND longitude BETWEEN 11.9 AND 13
        AND latitude BETWEEN 41.5 AND 42.3 AND method<>''))
);
CREATE INDEX catalog_access_street ON geo.civic_numbers(snapshot_id,street_id);
CREATE INDEX catalog_access_point ON geo.civic_numbers USING gist(point_m) WHERE point_m IS NOT NULL;
ALTER TABLE geo.streets ADD CONSTRAINT representative_access_fk
 FOREIGN KEY(snapshot_id,representative_access_id) REFERENCES geo.civic_numbers(snapshot_id,access_id);
CREATE TABLE geo.active_address_builds (
 singleton boolean PRIMARY KEY DEFAULT true CHECK(singleton),
 snapshot_id uuid NOT NULL REFERENCES geo.address_builds
);



CREATE FUNCTION geo.search_key(value text) RETURNS text
LANGUAGE sql IMMUTABLE STRICT SET search_path=pg_catalog,pg_temp AS $$
 SELECT btrim(regexp_replace(regexp_replace(regexp_replace(regexp_replace(regexp_replace(
  lower(translate(value,'ÀÁÂÃÄÅàáâãäåÈÉÊËèéêëÌÍÎÏìíîïÒÓÔÕÖòóôõöÙÚÛÜùúûüÇç',
  'AAAAAAaaaaaaEEEEeeeeIIIIiiiiOOOOOoooooUUUUuuuuCc')),
  '^\s*v\.?le\.?(\s+|$)','viale '), '^\s*(p\.?zza|p\.?za)\.?(\s+|$)','piazza '),
  '^\s*l\.?go\.?(\s+|$)','largo '),'^\s*v\.(\s+|$)','via '),'[^[:alnum:]]+',' ','g'))
$$;
CREATE FUNCTION geo.civic_key(value text) RETURNS text
LANGUAGE sql IMMUTABLE STRICT SET search_path=pg_catalog,pg_temp AS $$
 SELECT CASE WHEN lower(btrim(value)) ~ '^[0-9]+(?: */? *[a-z])?$'
  THEN regexp_replace(lower(btrim(value)),'[ /]+','','g') ELSE lower(btrim(value)) END
$$;
CREATE FUNCTION geo.civic_label(number text, exponent text, specificity text, metric text, snc text)
RETURNS text LANGUAGE sql IMMUTABLE STRICT SET search_path=pg_catalog,pg_temp AS $$
 SELECT (CASE WHEN metric<>'' THEN 'metri '||metric ELSE number END)||
  CASE WHEN exponent<>'' THEN '/'||exponent ELSE '' END||
  CASE WHEN specificity<>'' THEN ' '||specificity ELSE '' END||
  CASE WHEN snc<>'' THEN ' SNC '||snc ELSE '' END
$$;

ALTER TABLE geo.streets ADD COLUMN search_name text GENERATED ALWAYS AS(geo.search_key(name)) STORED;
ALTER TABLE geo.streets ADD COLUMN search_body text GENERATED ALWAYS AS(
 regexp_replace(geo.search_key(name),'^[^ ]+ +','')) STORED;
ALTER TABLE geo.civic_numbers ADD COLUMN match_key text GENERATED ALWAYS AS(
 geo.civic_key(geo.civic_label(civic,exponent,specificity,metric,snc))) STORED;
ALTER TABLE geo.civic_numbers ADD COLUMN civic_number bigint GENERATED ALWAYS AS(
 CASE WHEN civic ~ '^[0-9]{1,5}$' AND exponent='' AND specificity='' AND metric='' AND snc='' THEN civic::bigint END) STORED;
CREATE INDEX catalog_street_name ON geo.streets(snapshot_id,search_name text_pattern_ops);
CREATE INDEX catalog_street_body ON geo.streets(snapshot_id,search_body text_pattern_ops);
-- Monthly bulk refreshes must expose ready-to-search indexes without a pending-list vacuum.
CREATE INDEX catalog_street_name_trgm ON geo.streets USING gin(search_name public.gin_trgm_ops) WITH (fastupdate=off);
CREATE INDEX catalog_street_body_trgm ON geo.streets USING gin(search_body public.gin_trgm_ops) WITH (fastupdate=off);
CREATE INDEX catalog_civic_match ON geo.civic_numbers(snapshot_id,street_id,match_key text_pattern_ops);
CREATE INDEX catalog_civic_anchor ON geo.civic_numbers(snapshot_id,street_id,(civic_number % 2),civic_number)
 WHERE point_m IS NOT NULL AND civic_number IS NOT NULL;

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

CREATE FUNCTION geo.activate(identifier uuid, expected_active uuid DEFAULT NULL) RETURNS jsonb
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE current_id uuid; candidate geo.address_builds; street_total bigint; access_total bigint;
BEGIN
 PERFORM pg_advisory_xact_lock(217,1);
 SELECT snapshot_id INTO current_id FROM geo.active_address_builds;
 IF current_id=identifier THEN RETURN geo.status(); END IF;
 IF current_id IS DISTINCT FROM expected_active THEN
  RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='catalogue_activation_changed';
 END IF;
 PERFORM geo.require_staging(identifier);
 SELECT * INTO STRICT candidate FROM geo.address_builds WHERE snapshot_id=identifier;
 IF EXISTS(SELECT FROM geo.address_builds WHERE snapshot_id=current_id AND release_date>candidate.release_date) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='catalogue_downgrade_refused';
 END IF;
 SELECT count(*) INTO street_total FROM geo.streets WHERE snapshot_id=identifier;
 SELECT count(*) INTO access_total FROM geo.civic_numbers WHERE snapshot_id=identifier;
 IF street_total<>candidate.expected_streets OR access_total<>candidate.expected_accesses OR
    EXISTS(SELECT FROM geo.streets s LEFT JOIN geo.civic_numbers a
     ON (a.snapshot_id,a.street_id)=(s.snapshot_id,s.street_id)
     WHERE s.snapshot_id=identifier GROUP BY s.street_id,s.declared_accesses HAVING count(a.access_id)<>s.declared_accesses) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='catalogue_counts_mismatch';
 END IF;
 -- RDN2008 longitude=X, latitude=Y; EPSG formal axis order does not swap source fields.
 UPDATE geo.civic_numbers SET point_m=public.ST_Transform(
  public.ST_SetSRID(public.ST_MakePoint(longitude,latitude),6706),7792)
 WHERE snapshot_id=identifier AND longitude IS NOT NULL;
 -- Select an existing source access nearest the metric arithmetic mean; never a fabricated street entrance.
 WITH centres AS (
  SELECT street_id,public.ST_Centroid(public.ST_Collect(point_m)) AS centre FROM geo.civic_numbers
  WHERE snapshot_id=identifier AND point_m IS NOT NULL GROUP BY street_id
 ), representatives AS (
  SELECT DISTINCT ON(a.street_id) a.street_id,a.access_id FROM geo.civic_numbers a JOIN centres c USING(street_id)
  WHERE a.snapshot_id=identifier AND a.point_m IS NOT NULL
  ORDER BY a.street_id,public.ST_Distance(a.point_m,c.centre),a.access_id
 ) UPDATE geo.streets s SET representative_access_id=r.access_id FROM representatives r
 WHERE s.snapshot_id=identifier AND s.street_id=r.street_id;
 UPDATE geo.address_builds SET sealed=true,sealed_at=clock_timestamp() WHERE snapshot_id=identifier;
 INSERT INTO geo.active_address_builds VALUES(true,identifier)
 ON CONFLICT(singleton) DO UPDATE SET snapshot_id=EXCLUDED.snapshot_id;
 RETURN geo.status();
END $$;

CREATE FUNCTION geo.pin(expected uuid DEFAULT NULL) RETURNS uuid
LANGUAGE plpgsql STABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE identifier uuid;
BEGIN
 SELECT snapshot_id INTO identifier FROM geo.active_address_builds;
 IF identifier IS NULL THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='catalogue_unavailable'; END IF;
 IF expected IS NOT NULL AND expected<>identifier THEN
  RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='catalogue_snapshot_changed';
 END IF;
 RETURN identifier;
END $$;

CREATE FUNCTION geo.address_source(street text, civic text DEFAULT NULL, snapshot uuid DEFAULT NULL,
 allow_approximate_coordinates boolean DEFAULT false) RETURNS jsonb
LANGUAGE plpgsql STABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE identifier uuid:=geo.pin(snapshot); road geo.streets;
 access geo.civic_numbers; low_anchor geo.civic_numbers; high_anchor geo.civic_numbers;
 found_count bigint; membership text:='not_applicable'; point_kind text:='absent'; point jsonb;
 point_geometry public.geometry; numeric_civic bigint; distance_m double precision; reason text:='not_requested';
 rendered text; typed text:=nullif(btrim(civic),'');
BEGIN
 IF street IS NULL OR length(street)>10 OR length(coalesce(civic,''))>200 OR allow_approximate_coordinates IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_catalogue_address';
 END IF;
 SELECT * INTO road FROM geo.streets WHERE snapshot_id=identifier AND street_id=street;
 IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='catalogue_street_missing'; END IF;
 IF typed IS NULL THEN
  IF allow_approximate_coordinates AND road.representative_access_id IS NOT NULL THEN
   SELECT * INTO access FROM geo.civic_numbers WHERE snapshot_id=identifier AND access_id=road.representative_access_id;
   point_kind:='street_representative'; reason:='access_distribution_representative';
  ELSIF allow_approximate_coordinates THEN reason:='no_source_points'; END IF;
 ELSE
  SELECT count(*) INTO found_count FROM geo.civic_numbers
  WHERE snapshot_id=identifier AND street_id=street AND match_key=geo.civic_key(typed);
  membership:=CASE WHEN found_count>0 THEN 'catalogued' ELSE 'free' END;
  IF found_count>1 THEN
   reason:='ambiguous_civic';
  ELSIF found_count=1 THEN
   SELECT * INTO access FROM geo.civic_numbers
   WHERE snapshot_id=identifier AND street_id=street AND match_key=geo.civic_key(typed);
   IF access.point_m IS NOT NULL THEN point_kind:='source_civic'; reason:='source_coordinates';
   ELSE reason:='source_coordinates_absent'; END IF;
  ELSE reason:='uncatalogued_civic'; END IF;
  IF point_kind='absent' AND found_count<=1 AND allow_approximate_coordinates THEN
   IF typed !~ '^[0-9]{1,5}$' THEN reason:='unsupported_interpolation_civic';
   ELSE
    numeric_civic:=typed::bigint;
    SELECT * INTO low_anchor FROM geo.civic_numbers WHERE snapshot_id=identifier AND street_id=street
     AND point_m IS NOT NULL AND civic_number % 2=numeric_civic % 2 AND civic_number<numeric_civic
     ORDER BY civic_number DESC,access_id LIMIT 1;
    SELECT * INTO high_anchor FROM geo.civic_numbers WHERE snapshot_id=identifier AND street_id=street
     AND point_m IS NOT NULL AND civic_number % 2=numeric_civic % 2 AND civic_number>numeric_civic
     ORDER BY civic_number,access_id LIMIT 1;
    IF low_anchor.access_id IS NULL OR high_anchor.access_id IS NULL THEN reason:='insufficient_anchors';
    ELSIF EXISTS(SELECT FROM geo.civic_numbers WHERE snapshot_id=identifier AND street_id=street AND point_m IS NOT NULL
     AND (civic_number=low_anchor.civic_number AND access_id<>low_anchor.access_id OR
          civic_number=high_anchor.civic_number AND access_id<>high_anchor.access_id)) THEN reason:='ambiguous_anchors';
    ELSE
     distance_m:=public.ST_Distance(low_anchor.point_m,high_anchor.point_m);
     IF distance_m>200 THEN reason:='anchors_too_far';
     ELSE
      point_geometry:=public.ST_Transform(public.ST_LineInterpolatePoint(public.ST_MakeLine(low_anchor.point_m,high_anchor.point_m),
       (numeric_civic-low_anchor.civic_number)::double precision/(high_anchor.civic_number-low_anchor.civic_number)),6706);
      point_kind:='interpolated_civic'; reason:='straight_segment_estimate';
      point:=jsonb_build_object('longitude',public.ST_X(point_geometry),'latitude',public.ST_Y(point_geometry),
       'anchor_access_ids',jsonb_build_array(low_anchor.access_id,high_anchor.access_id),'anchor_distance_m',distance_m);
     END IF;
    END IF;
   END IF;
  END IF;
 END IF;
 IF point_kind IN ('source_civic','street_representative') THEN
  point:=jsonb_build_object('longitude',access.longitude,'latitude',access.latitude,'source_method',access.method,
   'source_access_id',access.access_id);
 END IF;
 IF point IS NOT NULL THEN point:=point||jsonb_build_object('kind',point_kind,'crs','EPSG:6706'); END IF;
 rendered:=road.name||CASE WHEN typed IS NOT NULL THEN ' '||CASE WHEN found_count=1
  THEN geo.civic_label(access.civic,access.exponent,access.specificity,access.metric,access.snc) ELSE typed END ELSE '' END||', Roma';
 RETURN jsonb_build_object('schema_version',1,'snapshot_id',identifier,'street_id',street,'access_id',
  CASE WHEN found_count=1 THEN access.access_id END,'id',identifier::text||':'||street||
  CASE WHEN found_count=1 THEN ':'||access.access_id ELSE '' END,
  'kind',CASE WHEN typed IS NULL THEN 'street' ELSE 'civic' END,'label',rendered,'membership',membership,
  'address',jsonb_build_object('street',road.name,'civic',CASE WHEN typed IS NULL THEN NULL
   WHEN found_count=1 THEN geo.civic_label(access.civic,access.exponent,access.specificity,access.metric,access.snc) ELSE typed END,
   'city','Roma','municipality_code','058091','province',NULL,'zip',NULL,'country','IT','original',civic,'formatted_address',rendered),
  'original',jsonb_build_object('street_id',street,'civic',civic),
  'civic_components',CASE WHEN found_count=1 THEN jsonb_build_object('number',access.civic,'exponent',access.exponent,
   'specificity',access.specificity,'metric',access.metric,'snc',access.snc) END,
  'source_fields',CASE WHEN found_count=1 THEN access.source_fields ELSE road.source_fields END,
  'point',point,'point_kind',point_kind,'diagnoses',jsonb_build_array(reason),'catalogue',geo.status());
END $$;

CREATE FUNCTION geo.address(street text, civic text DEFAULT NULL, snapshot uuid DEFAULT NULL,
 allow_approximate_coordinates boolean DEFAULT false) RETURNS jsonb
LANGUAGE plpgsql STABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE result jsonb; display text; rendered text; address jsonb;
BEGIN
 result:=geo.address_source(street,civic,snapshot,allow_approximate_coordinates);
 SELECT coalesce(display_name,name) INTO display FROM geo.streets
 WHERE snapshot_id=(result->>'snapshot_id')::uuid AND street_id=street;
 address:=result->'address';
 rendered:=display||CASE WHEN address->>'civic' IS NOT NULL THEN ' '||(address->>'civic') ELSE '' END||', Roma';
 RETURN result||jsonb_build_object('display_label',rendered,'display_address',
  address||jsonb_build_object('street',display,'formatted_address',rendered));
END $$;

CREATE FUNCTION geo.map_address(street text, civic text DEFAULT NULL, snapshot uuid DEFAULT NULL,
 allow_approximate_coordinates boolean DEFAULT false) RETURNS jsonb
LANGUAGE plpgsql STABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE result jsonb; source jsonb; projected public.geometry; map_point jsonb;
BEGIN
 result:=geo.address(street,civic,snapshot,allow_approximate_coordinates);
 source:=result->'point';
 IF source IS NOT NULL AND source<>'null'::jsonb THEN
  projected:=public.ST_Transform(public.ST_SetSRID(public.ST_MakePoint(
   (source->>'longitude')::double precision,(source->>'latitude')::double precision),6706),4326);
  map_point:=jsonb_build_object('longitude',public.ST_X(projected),'latitude',public.ST_Y(projected),
   'crs','EPSG:4326','source_crs','EPSG:6706');
 END IF;
 RETURN result||jsonb_build_object('map_point',map_point);
END $$;

CREATE FUNCTION geo.street_candidates(identifier uuid, query text)
RETURNS TABLE(street_id text,tier integer,score real)
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp SET pg_trgm.word_similarity_threshold='0.5' AS $$
 -- Materialize tiny normalized keys once, rather than evaluating regexes per street.
 WITH normalized AS MATERIALIZED (
  SELECT geo.search_key(value) AS key FROM unnest(ARRAY[query,
    (geo.split_civic(query))[1]]) value
  WHERE value IS NOT NULL
 ), keys AS MATERIALIZED (
  SELECT DISTINCT key FROM normalized WHERE length(key)>=3
 ), matches AS (
  SELECT s.street_id,CASE WHEN s.search_name=k.key OR s.search_body=k.key THEN 0
   WHEN s.search_name LIKE k.key||'%' OR s.search_body LIKE k.key||'%' OR s.search_body LIKE '% '||k.key||'%' THEN 1 ELSE 2 END AS tier,
   greatest(public.word_similarity(k.key,s.search_name),public.word_similarity(k.key,s.search_body)) AS score
  FROM keys k JOIN geo.streets s ON s.snapshot_id=identifier AND
   (s.search_name LIKE k.key||'%' OR s.search_body LIKE k.key||'%' OR s.search_body LIKE '% '||k.key||'%'
    OR s.search_name OPERATOR(public.%>) k.key OR s.search_body OPERATOR(public.%>) k.key)
 ), distinct_roads AS (
  SELECT DISTINCT ON(street_id) * FROM matches ORDER BY street_id,tier,score DESC
 ) SELECT * FROM distinct_roads ORDER BY tier,score DESC,street_id LIMIT 30
$$;

CREATE FUNCTION geo.suggest(query text, street text DEFAULT NULL, snapshot uuid DEFAULT NULL,
 allow_approximate_coordinates boolean DEFAULT false, input_revision text DEFAULT NULL) RETURNS jsonb
LANGUAGE plpgsql STABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE identifier uuid:=geo.pin(snapshot); q text:=btrim(query); key text; candidate record;
 results jsonb:='[]'; item jsonb; parsed text[]; road geo.streets; display text; outcome text:='no_match';
BEGIN
 IF query IS NULL OR length(query)>200 OR length(coalesce(input_revision,''))>200 OR allow_approximate_coordinates IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_catalogue_query';
 END IF;
 key:=geo.search_key(q);
 IF street IS NOT NULL THEN
  SELECT * INTO road FROM geo.streets WHERE snapshot_id=identifier AND street_id=street;
  IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='catalogue_street_missing'; END IF;
  IF q ~ '^[0-9]' THEN
   key:=replace(replace(replace(geo.civic_key(q),'\','\\'),'%','\%'),'_','\_');
   FOR candidate IN SELECT a.* FROM geo.civic_numbers a
    WHERE a.snapshot_id=identifier AND a.street_id=street AND
     (a.match_key LIKE key||'%' OR a.metric<>'' AND a.metric LIKE key||'%')
    ORDER BY CASE WHEN a.match_key=geo.civic_key(q) THEN 0 ELSE 1 END,
     CASE WHEN a.metric ~ '^[0-9]{1,6}$' THEN a.metric::numeric
      WHEN a.civic ~ '^[0-9]{1,5}$' THEN a.civic::numeric END NULLS LAST,
     a.civic,a.exponent,a.specificity,a.metric,a.snc,a.access_id LIMIT 10
   LOOP
    item:=geo.address(street,geo.civic_label(candidate.civic,
      candidate.exponent,candidate.specificity,candidate.metric,candidate.snc),identifier,allow_approximate_coordinates);
    item:=jsonb_set(item,'{address,original}',to_jsonb(query));
    results:=results||jsonb_build_array(item);
   END LOOP;
  ELSE outcome:='insufficient_input'; END IF;
 ELSIF length(q)<3 OR length(key)<3 THEN outcome:='insufficient_input';
 ELSE
  -- Types refine the same free-text search; they never create a compulsory selection step.
  FOR candidate IN SELECT DISTINCT split_part(search_name,' ',1) AS name FROM geo.streets
   WHERE snapshot_id=identifier AND search_name LIKE key||'%' AND position(' ' IN key)=0
   ORDER BY name LIMIT 3
  LOOP
   SELECT split_part(s.display_name,' ',1) INTO display FROM geo.streets s
   WHERE s.snapshot_id=identifier AND s.display_name IS NOT NULL AND s.search_name LIKE candidate.name||' %'
   ORDER BY (s.display_name IS DISTINCT FROM s.name) DESC,s.street_id LIMIT 1;
   results:=results||jsonb_build_array(jsonb_build_object('id','type:'||candidate.name,'kind','street_type',
    'label',upper(candidate.name),'display_label',coalesce(display,upper(candidate.name)),
    'refinement',candidate.name||' ','snapshot_id',identifier));
  END LOOP;
  parsed:=geo.split_civic(q);
  FOR candidate IN SELECT * FROM geo.street_candidates(identifier,q) LOOP
   EXIT WHEN jsonb_array_length(results)>=10;
   SELECT * INTO road FROM geo.streets WHERE snapshot_id=identifier AND street_id=candidate.street_id;
   IF parsed IS NOT NULL AND road.search_name<>key AND road.search_body<>key AND
    geo.search_key(parsed[1]) IN (road.search_name,road.search_body) THEN
    item:=geo.address(road.street_id,parsed[2],identifier,allow_approximate_coordinates);
   ELSE item:=geo.address(road.street_id,NULL,identifier,allow_approximate_coordinates); END IF;
   item:=jsonb_set(item,'{address,original}',to_jsonb(query));
   results:=results||jsonb_build_array(item);
  END LOOP;
 END IF;
 IF jsonb_array_length(results)>0 THEN outcome:='found'; END IF;
 RETURN jsonb_build_object('schema_version',1,'outcome',outcome,'suggestions',results,'snapshot_id',identifier,'original',query,
  'input_revision',input_revision,'catalogue',geo.status());
END $$;

CREATE FUNCTION geo.complete_build() RETURNS trigger
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    IF EXISTS(SELECT FROM geo.address_builds WHERE snapshot_id=NEW.snapshot_id AND NOT sealed) THEN
        RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='incomplete_address_build';
    END IF;
    RETURN NULL;
END $$;
CREATE CONSTRAINT TRIGGER complete_build AFTER INSERT ON geo.address_builds
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION geo.complete_build();

CREATE FUNCTION api.address_begin(publication date,street_source jsonb,access_source jsonb,
    street_count bigint,access_count bigint,mapping text DEFAULT 'legacy/1',
    normalization text DEFAULT 'source/0',outputs jsonb DEFAULT '{}') RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM access.require_write();
    PERFORM access.machine();
    RETURN geo.begin_build(publication,street_source,access_source,street_count,access_count,mapping,normalization,outputs);
END $$;

CREATE FUNCTION api.address_load_streets(identifier uuid,rows jsonb) RETURNS bigint
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM access.require_write();
    PERFORM access.machine();
    RETURN geo.load_streets(identifier,rows);
END $$;

CREATE FUNCTION api.address_load_civics(identifier uuid,rows jsonb) RETURNS bigint
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM access.require_write();
    PERFORM access.machine();
    RETURN geo.load_accesses(identifier,rows);
END $$;

CREATE FUNCTION api.address_activate(identifier uuid,expected_active uuid DEFAULT NULL) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM access.require_write();
    PERFORM access.machine();
    RETURN geo.activate(identifier,expected_active);
END $$;

CREATE FUNCTION api.address_status() RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM access.actor();
    RETURN geo.status();
END $$;

CREATE FUNCTION api.address_lookup(street text,civic text DEFAULT NULL,snapshot uuid DEFAULT NULL,
    allow_approximate_coordinates boolean DEFAULT false) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM access.actor();
    RETURN geo.map_address(street,civic,snapshot,allow_approximate_coordinates);
END $$;

CREATE FUNCTION api.address_suggest(query text,street text DEFAULT NULL,snapshot uuid DEFAULT NULL,
    allow_approximate_coordinates boolean DEFAULT false,input_revision text DEFAULT NULL) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM access.actor();
    RETURN geo.suggest(query,street,snapshot,allow_approximate_coordinates,input_revision);
END $$;

GRANT EXECUTE ON FUNCTION api.address_begin,api.address_load_streets,api.address_load_civics,
    api.address_activate TO egi_reference_writer;
GRANT EXECUTE ON FUNCTION api.address_status,api.address_lookup,api.address_suggest,
    api.territories TO egi_reference_writer,egi_map_reader,egi_app_editor,egi_importer;
GRANT EXECUTE ON FUNCTION api.territory_save TO egi_reference_writer,egi_app_editor;

CREATE TABLE i18n.languages (
    code text PRIMARY KEY CHECK(code ~ '^[a-z]{2,3}(-[A-Za-z0-9]{2,8})*$' AND length(code)<=35),
    native_name text NOT NULL CHECK(access.has_text(native_name)),
    english_name text NOT NULL CHECK(access.has_text(english_name)),
    direction text NOT NULL CHECK(direction IN ('ltr','rtl')),
    actor_id uuid NOT NULL REFERENCES access.actors
);
-- One bundle contains the complete immutable vocabulary revision, axis
-- memberships, term revisions and exact source mappings for this release.
CREATE TABLE taxonomy.vocabularies (
    vocabulary_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    code text NOT NULL UNIQUE CHECK(access.has_text(code))
);
CREATE TABLE taxonomy.axes (
    axis_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    vocabulary_id uuid NOT NULL REFERENCES taxonomy.vocabularies,
    code text NOT NULL CHECK(access.has_text(code)),
    UNIQUE (vocabulary_id,code)
);
CREATE TABLE taxonomy.terms (
    term_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    axis_id uuid NOT NULL REFERENCES taxonomy.axes,
    code text NOT NULL CHECK(access.has_text(code)),
    UNIQUE (axis_id,code),
    UNIQUE (axis_id,term_id)
);
CREATE TABLE i18n.content_units (
    content_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    entity_id uuid,
    term_id uuid REFERENCES taxonomy.terms,
    field text NOT NULL CHECK(access.has_text(field)),
    language text NOT NULL REFERENCES i18n.languages,
    original text NOT NULL CHECK(access.has_text(original)),
    digest text NOT NULL,
    CHECK (num_nonnulls(entity_id,term_id)=1 AND (field='term_label')=(term_id IS NOT NULL))
);
CREATE UNIQUE INDEX one_original ON i18n.content_units(coalesce(entity_id,term_id),field,language,digest);

CREATE TABLE taxonomy.releases (
    release_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    vocabulary_id uuid NOT NULL REFERENCES taxonomy.vocabularies,
    version text NOT NULL CHECK(access.has_text(version)),
    parent uuid REFERENCES taxonomy.releases,
    name text NOT NULL CHECK(access.has_text(name)),
    body jsonb NOT NULL,
    actor_id uuid NOT NULL REFERENCES access.actors,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (vocabulary_id,version)
);
CREATE TABLE taxonomy.release_axes (
    release_id uuid NOT NULL REFERENCES taxonomy.releases,
    axis_id uuid NOT NULL REFERENCES taxonomy.axes,
    label text NOT NULL CHECK(access.has_text(label)),
    PRIMARY KEY (release_id,axis_id)
);
CREATE TABLE taxonomy.term_revisions (
    release_id uuid NOT NULL,
    axis_id uuid NOT NULL,
    term_id uuid NOT NULL,
    label text NOT NULL CHECK(access.has_text(label)),
    label_content_id uuid REFERENCES i18n.content_units,
    definition text,
    valid_from date,
    valid_to date,
    PRIMARY KEY (release_id,axis_id,term_id),
    FOREIGN KEY (release_id,axis_id) REFERENCES taxonomy.release_axes,
    FOREIGN KEY (axis_id,term_id) REFERENCES taxonomy.terms(axis_id,term_id),
    CHECK (valid_to IS NULL OR valid_from IS NULL OR valid_from<valid_to)
);
CREATE TABLE taxonomy.broader_links (
    release_id uuid NOT NULL,
    axis_id uuid NOT NULL,
    term_id uuid NOT NULL,
    parent_id uuid NOT NULL,
    PRIMARY KEY (release_id,axis_id,term_id,parent_id),
    FOREIGN KEY (release_id,axis_id,term_id) REFERENCES taxonomy.term_revisions,
    FOREIGN KEY (release_id,axis_id,parent_id) REFERENCES taxonomy.term_revisions,
    CHECK (term_id<>parent_id)
);
CREATE TABLE taxonomy.source_mappings (
    release_id uuid NOT NULL,
    axis_id uuid NOT NULL,
    source_id uuid NOT NULL REFERENCES sources.registry,
    mapping_version text NOT NULL CHECK(access.has_text(mapping_version)),
    source_label text NOT NULL CHECK(access.has_text(source_label)),
    term_id uuid NOT NULL,
    PRIMARY KEY (release_id,axis_id,source_id,source_label),
    FOREIGN KEY (release_id,axis_id,term_id) REFERENCES taxonomy.term_revisions
);
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON taxonomy.releases
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON taxonomy.term_revisions
    FOR EACH ROW EXECUTE FUNCTION access.immutable();

CREATE FUNCTION api.vocabulary_release(p_code text,p_version text,p_body jsonb,p_base uuid DEFAULT NULL)
RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.machine(); vocab uuid; edition uuid; axis uuid; axis_body jsonb;
    prior taxonomy.releases; parent taxonomy.releases; mapping jsonb; child record;
BEGIN
    PERFORM access.require_write();
    PERFORM access.check_input(access.has_text(p_code) AND access.has_text(p_version),'invalid_vocabulary');
    PERFORM pg_advisory_xact_lock(hashtextextended(p_code,705));
    INSERT INTO taxonomy.vocabularies(code) VALUES(p_code) ON CONFLICT DO NOTHING;
    SELECT vocabulary_id INTO vocab FROM taxonomy.vocabularies WHERE code=p_code;
    IF p_base IS NOT NULL THEN
        SELECT * INTO parent FROM taxonomy.releases WHERE release_id=p_base AND vocabulary_id=vocab;
        PERFORM access.check_input(FOUND,'unknown_parent');
        p_body:=coalesce(p_body,parent.body);
    END IF;
    SELECT * INTO prior FROM taxonomy.releases WHERE vocabulary_id=vocab AND version=p_version;
    IF FOUND THEN
        PERFORM access.check_version(prior.body=p_body AND prior.parent IS NOT DISTINCT FROM p_base);
        RETURN prior.release_id;
    END IF;
    PERFORM access.check_input(access.shape(p_body,ARRAY['name','axes'],ARRAY['original_language']) AND jsonb_typeof(p_body->'axes')='array'
        AND jsonb_array_length(p_body->'axes')>0,'missing_axes');
    PERFORM access.check_input(NOT p_body?'original_language' OR EXISTS(
        SELECT FROM i18n.languages WHERE code=p_body->>'original_language'),'unregistered_term_language');
    INSERT INTO taxonomy.releases(vocabulary_id,version,parent,name,body,actor_id)
        VALUES(vocab,p_version,p_base,p_body->>'name',p_body,who) RETURNING release_id INTO edition;
    FOR axis_body IN SELECT value FROM jsonb_array_elements(p_body->'axes') LOOP
        PERFORM access.check_input(access.shape(axis_body,ARRAY['code','label','terms'],ARRAY['mappings'])
            AND jsonb_typeof(axis_body->'terms')='array' AND jsonb_array_length(axis_body->'terms')>0
            AND NOT EXISTS(SELECT FROM jsonb_array_elements(axis_body->'terms') t WHERE NOT
                access.shape(t,ARRAY['code','label'],ARRAY['definition','from','until','broader'])
                OR (t?'broader' AND jsonb_typeof(t->'broader')<>'array')),'invalid_terms');
        INSERT INTO taxonomy.axes(vocabulary_id,code) VALUES(vocab,axis_body->>'code') ON CONFLICT DO NOTHING;
        SELECT axis_id INTO axis FROM taxonomy.axes WHERE vocabulary_id=vocab AND code=axis_body->>'code';
        INSERT INTO taxonomy.release_axes VALUES(edition,axis,axis_body->>'label');
        INSERT INTO taxonomy.terms(axis_id,code)
            SELECT axis,t->>'code' FROM jsonb_array_elements(axis_body->'terms') t ON CONFLICT DO NOTHING;
        INSERT INTO taxonomy.term_revisions(release_id,axis_id,term_id,label,label_content_id,definition,valid_from,valid_to)
            SELECT edition,axis,k.term_id,t->>'label',
                CASE WHEN p_body?'original_language' THEN
                    i18n.unit(k.term_id,'term_label',p_body->>'original_language',t->>'label') END,
                t->>'definition',(t->>'from')::date,(t->>'until')::date
            FROM jsonb_array_elements(axis_body->'terms') t
            JOIN taxonomy.terms k ON k.axis_id=axis AND k.code=t->>'code';
        FOR child IN
            SELECT t->>'code' AS code,ref.parent_code FROM jsonb_array_elements(axis_body->'terms') t
            CROSS JOIN LATERAL jsonb_array_elements_text(t->'broader') ref(parent_code)
        LOOP
            INSERT INTO taxonomy.broader_links
                SELECT edition,axis,c.term_id,p.term_id FROM taxonomy.terms c CROSS JOIN taxonomy.terms p
                WHERE c.axis_id=axis AND p.axis_id=axis AND c.code=child.code AND p.code=child.parent_code;
            PERFORM access.check_input(FOUND,'unknown_parent_term');
        END LOOP;
        PERFORM access.check_input(NOT EXISTS (
            WITH RECURSIVE ancestors(leaf,ancestor) AS (
                SELECT term_id,parent_id FROM taxonomy.broader_links WHERE release_id=edition AND axis_id=axis
                UNION
                SELECT a.leaf,b.parent_id FROM ancestors a JOIN taxonomy.broader_links b
                    ON b.term_id=a.ancestor WHERE b.release_id=edition AND b.axis_id=axis
            ) SELECT FROM ancestors WHERE leaf=ancestor),'cyclic_vocabulary');
        FOR mapping IN SELECT value FROM jsonb_array_elements(axis_body->'mappings') LOOP
            PERFORM access.check_input(access.shape(mapping,ARRAY['source_id','version','label','term']),
                'invalid_mapping');
            PERFORM access.need('source',(mapping->>'source_id')::uuid,'read');
            INSERT INTO taxonomy.source_mappings
                SELECT edition,axis,(mapping->>'source_id')::uuid,mapping->>'version',mapping->>'label',term_id
                FROM taxonomy.terms WHERE axis_id=axis AND code=mapping->>'term';
            PERFORM access.check_input(FOUND,'unknown_mapped_term');
        END LOOP;
    END LOOP;
    RETURN edition;
END $$;

CREATE FUNCTION api.vocabulary_axes(p_release uuid DEFAULT NULL)
RETURNS TABLE(release_id uuid,vocabulary text,version text,axis_id uuid,axis_code text,label text)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM access.actor();
    RETURN QUERY SELECT r.release_id,v.code,r.version,a.axis_id,a.code,l.label
        FROM taxonomy.releases r JOIN taxonomy.vocabularies v USING(vocabulary_id)
        JOIN taxonomy.release_axes l ON l.release_id=r.release_id JOIN taxonomy.axes a ON a.axis_id=l.axis_id
        WHERE p_release IS NULL OR p_release=r.release_id ORDER BY v.code,r.version,a.code;
END $$;

CREATE FUNCTION api.vocabulary_terms(p_release uuid,p_axis uuid,p_search text DEFAULT '',
    p_date date DEFAULT current_date,p_limit integer DEFAULT 50,p_offset integer DEFAULT 0)
RETURNS TABLE(term_id uuid,code text,label text,definition text,broader uuid[],valid_from date,valid_to date)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM access.actor();
    PERFORM access.check_input(p_limit BETWEEN 1 AND 100 AND p_offset BETWEEN 0 AND 100000
        AND length(p_search)<=500 AND p_date IS NOT NULL,'invalid_page');
    RETURN QUERY SELECT k.term_id,k.code,t.label,t.definition,
        ARRAY(SELECT b.parent_id FROM taxonomy.broader_links b
            WHERE (b.release_id,b.axis_id,b.term_id)=(t.release_id,t.axis_id,t.term_id) ORDER BY b.parent_id),
        t.valid_from,t.valid_to FROM taxonomy.term_revisions t JOIN taxonomy.terms k ON k.term_id=t.term_id
        WHERE t.release_id=p_release AND t.axis_id=p_axis AND daterange(t.valid_from,t.valid_to,'[)') @> p_date
        AND strpos(lower(t.label),lower(p_search))>0 ORDER BY t.label,k.code LIMIT p_limit OFFSET p_offset;
END $$;

CREATE FUNCTION api.vocabulary_mapping(p_release uuid,p_axis uuid,p_source uuid)
RETURNS TABLE(source_label text,mapping_version text,term_id uuid)
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM access.need('source',p_source,'read',false);
    RETURN QUERY SELECT m.source_label,m.mapping_version,m.term_id FROM taxonomy.source_mappings m
        WHERE m.release_id=p_release AND m.axis_id=p_axis AND m.source_id=p_source ORDER BY m.source_label;
END $$;

GRANT EXECUTE ON FUNCTION api.vocabulary_release TO egi_reference_writer;
GRANT EXECUTE ON FUNCTION api.vocabulary_axes,api.vocabulary_terms,api.vocabulary_mapping
    TO egi_reference_writer,egi_app_editor,egi_importer;

-- One task per selected original, even when several services share it.
-- Prior releases retain the exact approved publication they selected.
CREATE TABLE i18n.translation_update_requests (
    catalogue_id uuid NOT NULL,
    content_id uuid NOT NULL REFERENCES i18n.content_units,
    PRIMARY KEY (catalogue_id,content_id)
);
CREATE TABLE i18n.translations (
    translation_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    catalogue_id uuid NOT NULL,
    content_id uuid NOT NULL REFERENCES i18n.content_units,
    language text NOT NULL REFERENCES i18n.languages,
    translated text NOT NULL CHECK(access.has_text(translated)),
    origin text NOT NULL CHECK(origin IN ('human','ai','ai_verified')),
    model text,
    previous_id uuid,
    actor_id uuid NOT NULL REFERENCES access.actors,
    reason text NOT NULL CHECK(access.has_text(reason)),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (catalogue_id,content_id,language,translation_id),
    FOREIGN KEY (catalogue_id,content_id,language,previous_id)
        REFERENCES i18n.translations(catalogue_id,content_id,language,translation_id),
    CHECK (origin<>'ai_verified' OR previous_id IS NOT NULL),
    CHECK ((origin='human' AND model IS NULL) OR (origin IN ('ai','ai_verified') AND access.has_text(model)))
);
CREATE TABLE i18n.translation_reviews (
    review_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    translation_id uuid UNIQUE NOT NULL REFERENCES i18n.translations,
    approved boolean NOT NULL,
    reason text NOT NULL CHECK(access.has_text(reason)),
    actor_id uuid NOT NULL REFERENCES access.actors,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (review_id,translation_id)
);
CREATE TABLE i18n.translation_publications (
    publication_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    catalogue_id uuid NOT NULL,
    content_id uuid NOT NULL,
    language text NOT NULL,
    translation_id uuid UNIQUE NOT NULL,
    review_id uuid NOT NULL,
    actor_id uuid NOT NULL REFERENCES access.actors,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    FOREIGN KEY (catalogue_id,content_id,language,translation_id)
        REFERENCES i18n.translations(catalogue_id,content_id,language,translation_id),
    FOREIGN KEY (review_id,translation_id) REFERENCES i18n.translation_reviews(review_id,translation_id),
    UNIQUE (catalogue_id,content_id,language,publication_id)
);
CREATE TABLE i18n.translation_heads (
    catalogue_id uuid NOT NULL,
    content_id uuid NOT NULL,
    language text NOT NULL,
    publication_id uuid NOT NULL,
    PRIMARY KEY (catalogue_id,content_id,language),
    FOREIGN KEY (catalogue_id,content_id,language,publication_id)
        REFERENCES i18n.translation_publications(catalogue_id,content_id,language,publication_id)
);
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON i18n.content_units
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON i18n.translations
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON i18n.translation_reviews
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON i18n.translation_publications
    FOR EACH ROW EXECUTE FUNCTION access.immutable();

CREATE FUNCTION api.register_language(p_code text,p_native text,p_english text,p_direction text) RETURNS text
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.actor(true);
BEGIN
    IF access.member('egi_app_editor') THEN PERFORM access.require_admin(); END IF;
    INSERT INTO i18n.languages VALUES(p_code,p_native,p_english,p_direction,who) ON CONFLICT DO NOTHING;
    PERFORM access.check_version(EXISTS(SELECT FROM i18n.languages WHERE code=p_code
        AND (native_name,english_name,direction)=(p_native,p_english,p_direction)));
    RETURN p_code;
END $$;

CREATE FUNCTION api.languages() RETURNS TABLE(code text,native_name text,english_name text,direction text)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM access.actor();
    RETURN QUERY SELECT l.code,l.native_name,l.english_name,l.direction FROM i18n.languages l ORDER BY l.code;
END $$;

CREATE FUNCTION i18n.unit(entity uuid,path text,lang text,value text) RETURNS uuid
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE result uuid; fingerprint text:=access.digest(to_jsonb(value));
BEGIN
    INSERT INTO i18n.content_units(entity_id,term_id,field,language,original,digest)
        VALUES(CASE WHEN path<>'term_label' THEN entity END,CASE WHEN path='term_label' THEN entity END,
            path,lang,value,fingerprint) ON CONFLICT DO NOTHING;
    SELECT content_id INTO result FROM i18n.content_units
        WHERE coalesce(entity_id,term_id)=entity AND field=path AND language=lang AND digest=fingerprint AND original=value;
    PERFORM access.check_version(result IS NOT NULL);
    RETURN result;
END $$;

CREATE FUNCTION i18n.require_target(scope uuid,unit uuid) RETURNS void
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM FROM i18n.translation_update_requests
        WHERE catalogue_id=scope AND content_id=unit FOR SHARE;
    PERFORM access.check_version(FOUND);
END $$;

CREATE FUNCTION api.translation_propose(p_catalogue uuid,p_content uuid,p_language text,p_text text,
    p_origin text,p_model text,p_reason text,p_previous uuid DEFAULT NULL) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.need('catalogue',p_catalogue,'edit'); result uuid;
BEGIN
    PERFORM i18n.require_target(p_catalogue,p_content);
    PERFORM access.check_input(EXISTS(SELECT FROM i18n.content_units WHERE content_id=p_content
        AND language<>p_language),'same_language');
    IF p_origin='ai_verified' THEN
        PERFORM access.need('catalogue',p_catalogue,'verify');
        PERFORM access.check_input(EXISTS(SELECT FROM i18n.translations t
            WHERE t.translation_id=p_previous AND t.catalogue_id=p_catalogue AND t.content_id=p_content
                AND t.language=p_language AND t.origin IN ('ai','ai_verified') AND t.model=p_model),
            'verified_ai_requires_origin');
    ELSIF p_previous IS NOT NULL THEN
        PERFORM access.check_version(EXISTS(SELECT FROM i18n.translations t
            WHERE t.translation_id=p_previous AND t.catalogue_id=p_catalogue AND t.content_id=p_content
                AND t.language=p_language));
    END IF;
    INSERT INTO i18n.translations(catalogue_id,content_id,language,translated,origin,model,previous_id,actor_id,reason)
        VALUES(p_catalogue,p_content,p_language,p_text,p_origin,p_model,p_previous,who,p_reason)
        RETURNING translation_id INTO result;
    RETURN result;
END $$;

CREATE FUNCTION api.translation_review(p_catalogue uuid,p_translation uuid,p_approved boolean,p_reason text)
RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.need('catalogue',p_catalogue,'approve'); result uuid; unit uuid;
BEGIN
    SELECT content_id INTO unit FROM i18n.translations
        WHERE translation_id=p_translation AND catalogue_id=p_catalogue;
    PERFORM access.authorize(FOUND);
    PERFORM i18n.require_target(p_catalogue,unit);
    INSERT INTO i18n.translation_reviews(translation_id,approved,reason,actor_id)
        VALUES(p_translation,p_approved,p_reason,who) RETURNING review_id INTO result;
    RETURN result;
END $$;

CREATE FUNCTION api.translation_publish(p_catalogue uuid,p_translation uuid,p_review uuid,p_expected uuid)
RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.need('catalogue',p_catalogue,'publish'); result uuid; candidate i18n.translations; prior uuid;
BEGIN
    SELECT t.* INTO candidate FROM i18n.translations t JOIN i18n.translation_reviews r USING(translation_id)
        WHERE t.translation_id=p_translation AND t.catalogue_id=p_catalogue AND r.approved AND r.review_id=p_review;
    PERFORM access.authorize(FOUND);
    PERFORM i18n.require_target(p_catalogue,candidate.content_id);
    PERFORM pg_advisory_xact_lock(hashtextextended(p_catalogue::text||candidate.content_id::text||candidate.language,705));
    SELECT publication_id INTO prior FROM i18n.translation_heads WHERE catalogue_id=p_catalogue
        AND content_id=candidate.content_id AND language=candidate.language;
    PERFORM access.check_version(prior IS NOT DISTINCT FROM p_expected);
    INSERT INTO i18n.translation_publications(catalogue_id,content_id,language,translation_id,review_id,actor_id)
        VALUES(p_catalogue,candidate.content_id,candidate.language,p_translation,p_review,who)
        RETURNING publication_id INTO result;
    INSERT INTO i18n.translation_heads VALUES(p_catalogue,candidate.content_id,candidate.language,result)
        ON CONFLICT (catalogue_id,content_id,language) DO UPDATE SET publication_id=excluded.publication_id;
    RETURN result;
END $$;

CREATE FUNCTION i18n.resolve(scope uuid,unit uuid,requested text,pin uuid) RETURNS jsonb
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT jsonb_build_object('text',coalesce(t.translated,u.original),'language',l.code,
        'direction',l.direction,'translation_class',coalesce(t.origin,'original'),
        'fallback',t.translated IS NULL AND requested IS NOT NULL AND requested<>u.language)
    FROM i18n.content_units u
    LEFT JOIN i18n.translation_publications p ON p.publication_id=pin AND p.catalogue_id=scope
        AND p.content_id=u.content_id AND p.language=requested
    LEFT JOIN i18n.translations t USING(translation_id)
    JOIN i18n.languages l ON l.code=coalesce(t.language,u.language)
    WHERE u.content_id=unit
$$;

CREATE FUNCTION api.translation_worklist(p_catalogue uuid,p_language text,p_limit integer DEFAULT 100,
    p_offset integer DEFAULT 0) RETURNS SETOF jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM access.need('catalogue',p_catalogue,'edit',false);
    PERFORM access.check_input(p_limit BETWEEN 1 AND 500 AND p_offset>=0 AND
        EXISTS(SELECT FROM i18n.languages WHERE code=p_language),'invalid_translation_page');
    RETURN QUERY
        SELECT jsonb_build_object('content_id',u.content_id,'entity_id',u.entity_id,'term_id',u.term_id,'field',u.field,
            'original',u.original,'language',u.language,'target',p_language,'published',h.publication_id,
            'value',i18n.resolve(p_catalogue,u.content_id,p_language,h.publication_id),
            'status',CASE WHEN h.publication_id IS NOT NULL THEN 'complete'
                WHEN EXISTS(SELECT FROM i18n.content_units v JOIN i18n.translation_heads prev USING(content_id)
                    WHERE coalesce(v.entity_id,v.term_id)=coalesce(u.entity_id,u.term_id)
                    AND v.field=u.field AND prev.language=p_language
                    AND prev.catalogue_id=p_catalogue) THEN 'stale' ELSE 'open' END,
            'proposals',coalesce((SELECT jsonb_agg(to_jsonb(t)||jsonb_build_object('review',to_jsonb(r))
                ORDER BY t.created_at,t.translation_id) FROM i18n.translations t
                LEFT JOIN i18n.translation_reviews r USING(translation_id)
                WHERE t.catalogue_id=p_catalogue AND t.content_id=u.content_id AND t.language=p_language),'[]'))
        FROM i18n.content_units u LEFT JOIN i18n.translation_heads h ON h.catalogue_id=p_catalogue
            AND h.language=p_language AND h.content_id=u.content_id
        WHERE u.language<>p_language AND EXISTS(SELECT FROM i18n.translation_update_requests q
            WHERE q.catalogue_id=p_catalogue AND q.content_id=u.content_id)
        ORDER BY coalesce(u.entity_id,u.term_id),u.field,u.content_id LIMIT p_limit OFFSET p_offset;
END $$;

GRANT EXECUTE ON FUNCTION api.register_language TO egi_reference_writer,egi_app_editor;
GRANT EXECUTE ON FUNCTION api.languages TO egi_reference_writer,egi_app_editor,egi_importer,egi_map_reader;
GRANT EXECUTE ON FUNCTION api.translation_worklist,api.translation_propose,api.translation_review,
    api.translation_publish TO egi_reference_writer,egi_app_editor;

COMMENT ON COLUMN geo.streets.search_name IS 'Normalized street name for prefix and trigram lookup.';
COMMENT ON COLUMN geo.streets.search_body IS 'Normalized street name after the street type.';
COMMENT ON COLUMN geo.civic_numbers.match_key IS 'Conservative case and slash folding for exact civic matches.';
COMMENT ON COLUMN geo.civic_numbers.civic_number IS 'Plain integer when unqualified. Null for entries ineligible for interpolation.';

COMMENT ON FUNCTION api.territory_save IS 'Save a named territory and optional boundary against its expected revision.';
COMMENT ON FUNCTION api.territories IS 'List current territory names and their exact revision identifiers.';
COMMENT ON FUNCTION api.address_begin IS 'Verify ANNCSU receipts and reserve or reuse a build.';
COMMENT ON FUNCTION api.address_load_streets IS 'Append up to ten thousand streets to a staging build.';
COMMENT ON FUNCTION api.address_load_civics IS 'Append civic records and original coordinates to a staging build.';
COMMENT ON FUNCTION api.address_activate IS 'Validate totals, compute metric positions and atomically switch the active build.';
COMMENT ON FUNCTION api.address_status IS 'Read active source hashes, licensing and transformation metadata.';
COMMENT ON FUNCTION api.address_lookup IS 'Resolve one exact or free civic with optional estimates and an explicit map point.';
COMMENT ON FUNCTION api.address_suggest IS 'Return bounded normalized street or civic suggestions for the active build.';
COMMENT ON FUNCTION api.vocabulary_release IS 'Install a complete vocabulary version or fork one earlier release.';
COMMENT ON FUNCTION api.vocabulary_axes IS 'List exact release and axis identifiers.';
COMMENT ON FUNCTION api.vocabulary_terms IS 'Find effective concepts and their broader terms in a single release.';
COMMENT ON FUNCTION api.vocabulary_mapping IS 'Resolve authorized source labels using a versioned mapping.';
COMMENT ON FUNCTION api.register_language IS 'Register a language name and writing direction without replacing an earlier definition.';
COMMENT ON FUNCTION api.languages IS 'List registered languages and text directions.';
COMMENT ON FUNCTION api.translation_propose IS 'Record a human or AI wording for the currently selected original.';
COMMENT ON FUNCTION api.translation_review IS 'Approve or refuse one exact candidate with attribution.';
COMMENT ON FUNCTION api.translation_publish IS 'Advance the approved translation pointer after review and a version check.';
COMMENT ON FUNCTION api.translation_worklist IS 'Inspect current original fields, proposals and fallback by catalogue and language.';
COMMENT ON TABLE geo.territories IS 'Named area with a pointer to its currently selected shape.';
COMMENT ON COLUMN geo.territories.territory_id IS 'Stable geographic area. Its boundary is versioned independently.';
COMMENT ON COLUMN geo.territories.code IS 'Stable machine-readable code in this scope.';
COMMENT ON COLUMN geo.territories.head IS 'Currently selected immutable revision.';
COMMENT ON TABLE geo.territory_revisions IS 'One name and optional boundary at an exact version.';
COMMENT ON COLUMN geo.territory_revisions.territory_id IS 'Stable geographic area. Its boundary is versioned independently.';
COMMENT ON COLUMN geo.territory_revisions.revision_id IS 'Identifier of an exact immutable revision.';
COMMENT ON COLUMN geo.territory_revisions.name IS 'Display name preserved as entered.';
COMMENT ON COLUMN geo.territory_revisions.boundary IS 'Optional reviewed area in EPSG:4326. Absence implies no polygon inference.';
COMMENT ON COLUMN geo.territory_revisions.actor_id IS 'Human or registered service actor responsible for this action.';
COMMENT ON COLUMN geo.territory_revisions.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON TABLE geo.address_builds IS 'One Rome ANNCSU build, source receipts and transformation versions.';
COMMENT ON COLUMN geo.address_builds.snapshot_id IS 'Pinned ANNCSU build identity.';
COMMENT ON COLUMN geo.address_builds.dataset IS 'Rome municipal ANNCSU reference set.';
COMMENT ON COLUMN geo.address_builds.release_date IS 'Publication date shared by the two original archives.';
COMMENT ON COLUMN geo.address_builds.mapping_version IS 'Version of the mapping applied to the source records.';
COMMENT ON COLUMN geo.address_builds.normalization_version IS 'Typography version supplied by the importer.';
COMMENT ON COLUMN geo.address_builds.build_key IS 'SHA-256 of the compact ISO date, street digest, civic digest and transformation versions.';
COMMENT ON COLUMN geo.address_builds.output_hashes IS 'Street and civic output digests for a derived build. Empty for source-only imports.';
COMMENT ON COLUMN geo.address_builds.street_receipt IS 'Attributed street archive receipt including URL, digest, byte count and dates.';
COMMENT ON COLUMN geo.address_builds.access_receipt IS 'Attributed access archive receipt including URL, digest, byte count and dates.';
COMMENT ON COLUMN geo.address_builds.expected_streets IS 'Declared street row count before import.';
COMMENT ON COLUMN geo.address_builds.expected_accesses IS 'Declared civic record count before import.';
COMMENT ON COLUMN geo.address_builds.sealed IS 'True after validation and activation. Staging cannot survive commit.';
COMMENT ON COLUMN geo.address_builds.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON COLUMN geo.address_builds.sealed_at IS 'Time of first successful activation, absent during load.';
COMMENT ON TABLE geo.streets IS 'One official street and its optional representative entrance.';
COMMENT ON COLUMN geo.streets.snapshot_id IS 'Pinned ANNCSU build identity.';
COMMENT ON COLUMN geo.streets.street_id IS 'Opaque ANNCSU street identifier inside the build.';
COMMENT ON COLUMN geo.streets.municipality_code IS 'ISTAT code 058091 for Roma.';
COMMENT ON COLUMN geo.streets.name IS 'Original street name, independent of typography.';
COMMENT ON COLUMN geo.streets.display_name IS 'Importer-prepared spelling. Null on source-only builds.';
COMMENT ON COLUMN geo.streets.declared_accesses IS 'Expected number of civic rows on this street.';
COMMENT ON COLUMN geo.streets.source_fields IS 'Original administrative fields retained for attribution.';
COMMENT ON COLUMN geo.streets.representative_access_id IS 'Existing access nearest the metric centroid. Null without located accesses.';
COMMENT ON TABLE geo.civic_numbers IS 'Source civic entry including incomplete and unlocated addresses.';
COMMENT ON COLUMN geo.civic_numbers.snapshot_id IS 'Pinned ANNCSU build identity.';
COMMENT ON COLUMN geo.civic_numbers.access_id IS 'Opaque ANNCSU entry key in this snapshot.';
COMMENT ON COLUMN geo.civic_numbers.street_id IS 'Opaque ANNCSU street identifier inside the build.';
COMMENT ON COLUMN geo.civic_numbers.civic IS 'Original street number or empty string when unavailable.';
COMMENT ON COLUMN geo.civic_numbers.exponent IS 'Source suffix or empty string.';
COMMENT ON COLUMN geo.civic_numbers.specificity IS 'Source civic qualifier or empty string.';
COMMENT ON COLUMN geo.civic_numbers.metric IS 'Original metric distance token or empty string.';
COMMENT ON COLUMN geo.civic_numbers.snc IS 'Original unnumbered civic marker or empty string.';
COMMENT ON COLUMN geo.civic_numbers.longitude IS 'Source EPSG:6706 X in degrees east. Null without coordinates.';
COMMENT ON COLUMN geo.civic_numbers.latitude IS 'Source EPSG:6706 Y in degrees north. Null without coordinates.';
COMMENT ON COLUMN geo.civic_numbers.method IS 'ANNCSU coordinate method code, empty when unknown.';
COMMENT ON COLUMN geo.civic_numbers.source_fields IS 'Original administrative fields retained for attribution.';
COMMENT ON COLUMN geo.civic_numbers.point_m IS 'Metric source point in EPSG:7792, in metres. Null without a source pair.';
COMMENT ON TABLE geo.active_address_builds IS 'Compare-and-swap pointer for the Rome reference dataset.';
COMMENT ON COLUMN geo.active_address_builds.singleton IS 'One active pointer for the Rome dataset.';
COMMENT ON COLUMN geo.active_address_builds.snapshot_id IS 'Pinned ANNCSU build identity.';
COMMENT ON TABLE taxonomy.vocabularies IS 'Stable vocabulary independent of publication.';
COMMENT ON COLUMN taxonomy.vocabularies.vocabulary_id IS 'Stable vocabulary identity across releases.';
COMMENT ON COLUMN taxonomy.vocabularies.code IS 'Stable machine-readable code in this scope.';
COMMENT ON TABLE taxonomy.axes IS 'One dimension within a vocabulary.';
COMMENT ON COLUMN taxonomy.axes.axis_id IS 'Exact classification dimension within a vocabulary.';
COMMENT ON COLUMN taxonomy.axes.vocabulary_id IS 'Stable vocabulary identity across releases.';
COMMENT ON COLUMN taxonomy.axes.code IS 'Stable machine-readable code in this scope.';
COMMENT ON TABLE taxonomy.terms IS 'Stable concept code within one axis.';
COMMENT ON COLUMN taxonomy.terms.term_id IS 'Stable term identifier within an axis.';
COMMENT ON COLUMN taxonomy.terms.axis_id IS 'Exact classification dimension within a vocabulary.';
COMMENT ON COLUMN taxonomy.terms.code IS 'Stable machine-readable code in this scope.';
COMMENT ON TABLE taxonomy.releases IS 'One sealed vocabulary release and its immutable producer inputs.';
COMMENT ON COLUMN taxonomy.releases.release_id IS 'Immutable vocabulary edition.';
COMMENT ON COLUMN taxonomy.releases.vocabulary_id IS 'Stable vocabulary identity across releases.';
COMMENT ON COLUMN taxonomy.releases.version IS 'Producer edition label scoped to one vocabulary.';
COMMENT ON COLUMN taxonomy.releases.parent IS 'Optional exact parent release for a deliberate fork.';
COMMENT ON COLUMN taxonomy.releases.name IS 'Display name preserved as entered.';
COMMENT ON COLUMN taxonomy.releases.body IS 'Complete producer bundle including original terms and mappings.';
COMMENT ON COLUMN taxonomy.releases.actor_id IS 'Human or registered service actor responsible for this action.';
COMMENT ON COLUMN taxonomy.releases.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON TABLE taxonomy.release_axes IS 'Exact membership and label of an axis in a release.';
COMMENT ON COLUMN taxonomy.release_axes.release_id IS 'Immutable vocabulary edition.';
COMMENT ON COLUMN taxonomy.release_axes.axis_id IS 'Exact classification dimension within a vocabulary.';
COMMENT ON COLUMN taxonomy.release_axes.label IS 'Human-readable label as supplied.';
COMMENT ON TABLE taxonomy.term_revisions IS 'One term definition and effective interval in a release.';
COMMENT ON COLUMN taxonomy.term_revisions.release_id IS 'Immutable vocabulary edition.';
COMMENT ON COLUMN taxonomy.term_revisions.axis_id IS 'Exact classification dimension within a vocabulary.';
COMMENT ON COLUMN taxonomy.term_revisions.term_id IS 'Stable term identifier within an axis.';
COMMENT ON COLUMN taxonomy.term_revisions.label IS 'Human-readable label as supplied.';
COMMENT ON COLUMN taxonomy.term_revisions.label_content_id IS 'Exact original term label. Null for a bundle without a declared source language.';
COMMENT ON COLUMN taxonomy.term_revisions.definition IS 'Optional definition of the term in this edition.';
COMMENT ON COLUMN taxonomy.term_revisions.valid_from IS 'Inclusive first effective date. Null for an open start.';
COMMENT ON COLUMN taxonomy.term_revisions.valid_to IS 'Exclusive upper date. Null for an open end.';
COMMENT ON TABLE taxonomy.broader_links IS 'One directed edge to a broader term in the same edition. Cycles are rejected.';
COMMENT ON COLUMN taxonomy.broader_links.release_id IS 'Immutable vocabulary edition.';
COMMENT ON COLUMN taxonomy.broader_links.axis_id IS 'Exact classification dimension within a vocabulary.';
COMMENT ON COLUMN taxonomy.broader_links.term_id IS 'Stable term identifier within an axis.';
COMMENT ON COLUMN taxonomy.broader_links.parent_id IS 'Broader concept in the same edition and axis.';
COMMENT ON TABLE taxonomy.source_mappings IS 'Original producer label mapped to an exact released term.';
COMMENT ON COLUMN taxonomy.source_mappings.release_id IS 'Immutable vocabulary edition.';
COMMENT ON COLUMN taxonomy.source_mappings.axis_id IS 'Exact classification dimension within a vocabulary.';
COMMENT ON COLUMN taxonomy.source_mappings.source_id IS 'Registered origin of the material.';
COMMENT ON COLUMN taxonomy.source_mappings.mapping_version IS 'Version of the mapping applied to the source records.';
COMMENT ON COLUMN taxonomy.source_mappings.source_label IS 'Original upstream label, without editorial normalization.';
COMMENT ON COLUMN taxonomy.source_mappings.term_id IS 'Stable term identifier within an axis.';
COMMENT ON TABLE i18n.languages IS 'Available language and writing direction, separate from service delivery.';
COMMENT ON COLUMN i18n.languages.code IS 'Stable machine-readable code in this scope.';
COMMENT ON COLUMN i18n.languages.native_name IS 'Language name in its own script.';
COMMENT ON COLUMN i18n.languages.english_name IS 'Language name in English.';
COMMENT ON COLUMN i18n.languages.direction IS 'Reading direction for displaying the resolved text.';
COMMENT ON COLUMN i18n.languages.actor_id IS 'Human or registered service actor responsible for this action.';
COMMENT ON TABLE i18n.content_units IS 'One exact original in its source language for an entity field or a term label.';
COMMENT ON COLUMN i18n.content_units.content_id IS 'Original wording identity shared by unchanged revisions of one field.';
COMMENT ON COLUMN i18n.content_units.entity_id IS 'Stable typed entity independently of its revision. Null for a term label.';
COMMENT ON COLUMN i18n.content_units.term_id IS 'Stable vocabulary term. Null for entity text. Exactly one of term_id and entity_id identifies the original.';
COMMENT ON COLUMN i18n.content_units.field IS 'Field path within the described entity.';
COMMENT ON COLUMN i18n.content_units.language IS 'Registered language code for the wording.';
COMMENT ON COLUMN i18n.content_units.original IS 'Untranslated original field value.';
COMMENT ON COLUMN i18n.content_units.digest IS 'SHA-256 of canonical JSONB text in UTF-8.';
COMMENT ON TABLE i18n.translation_update_requests IS 'Selected entity fields and adopted term labels with translation work in this catalogue.';
COMMENT ON COLUMN i18n.translation_update_requests.catalogue_id IS 'Local catalogue identity. A reference does not confer access.';
COMMENT ON COLUMN i18n.translation_update_requests.content_id IS 'Original wording identity shared by unchanged revisions of one field.';
COMMENT ON TABLE i18n.translations IS 'A human or machine candidate for an exact original in one catalogue.';
COMMENT ON COLUMN i18n.translations.translation_id IS 'Exact proposed wording in the target language.';
COMMENT ON COLUMN i18n.translations.catalogue_id IS 'Local catalogue identity. A reference does not confer access.';
COMMENT ON COLUMN i18n.translations.content_id IS 'Original wording identity shared by unchanged revisions of one field.';
COMMENT ON COLUMN i18n.translations.language IS 'Registered language code for the wording.';
COMMENT ON COLUMN i18n.translations.translated IS 'Exact proposed translation.';
COMMENT ON COLUMN i18n.translations.origin IS 'Human, AI or linguistically verified AI wording. Editorial approval alone never changes this class.';
COMMENT ON COLUMN i18n.translations.previous_id IS 'Preceding candidate for the same catalogue, original and language. Required for linguistic verification of AI wording.';
COMMENT ON COLUMN i18n.translations.model IS 'Provider model identifier for machine work. Absent for human authorship.';
COMMENT ON COLUMN i18n.translations.actor_id IS 'Human or registered service actor responsible for this action.';
COMMENT ON COLUMN i18n.translations.reason IS 'Rationale supplied by the responsible actor.';
COMMENT ON COLUMN i18n.translations.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON TABLE i18n.translation_reviews IS 'One accountable review per translation proposal.';
COMMENT ON COLUMN i18n.translation_reviews.review_id IS 'Decision identifier binding a review to an exact candidate.';
COMMENT ON COLUMN i18n.translation_reviews.translation_id IS 'Exact proposed wording in the target language.';
COMMENT ON COLUMN i18n.translation_reviews.approved IS 'Whether the candidate passed this review.';
COMMENT ON COLUMN i18n.translation_reviews.reason IS 'Rationale supplied by the responsible actor.';
COMMENT ON COLUMN i18n.translation_reviews.actor_id IS 'Human or registered service actor responsible for this action.';
COMMENT ON COLUMN i18n.translation_reviews.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON TABLE i18n.translation_publications IS 'Approved wording eligible for the next frozen catalogue selection.';
COMMENT ON COLUMN i18n.translation_publications.publication_id IS 'Approved translation publication, independent of catalogue activation.';
COMMENT ON COLUMN i18n.translation_publications.catalogue_id IS 'Local catalogue identity. A reference does not confer access.';
COMMENT ON COLUMN i18n.translation_publications.content_id IS 'Original wording identity shared by unchanged revisions of one field.';
COMMENT ON COLUMN i18n.translation_publications.language IS 'Registered language code for the wording.';
COMMENT ON COLUMN i18n.translation_publications.translation_id IS 'Exact proposed wording in the target language.';
COMMENT ON COLUMN i18n.translation_publications.review_id IS 'Decision identifier binding a review to an exact candidate.';
COMMENT ON COLUMN i18n.translation_publications.actor_id IS 'Human or registered service actor responsible for this action.';
COMMENT ON COLUMN i18n.translation_publications.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON TABLE i18n.translation_heads IS 'Current approved wording per catalogue, original text and target language.';
COMMENT ON COLUMN i18n.translation_heads.catalogue_id IS 'Local catalogue identity. A reference does not confer access.';
COMMENT ON COLUMN i18n.translation_heads.content_id IS 'Original wording identity shared by unchanged revisions of one field.';
COMMENT ON COLUMN i18n.translation_heads.language IS 'Registered language code for the wording.';
COMMENT ON COLUMN i18n.translation_heads.publication_id IS 'Approved translation publication, independent of catalogue activation.';

COMMENT ON FUNCTION geo.activate IS 'Verify loaded reference counts and switch the active build using its expected predecessor.';
COMMENT ON FUNCTION geo.address IS 'Resolve a requested street or civic against the exact reference with prepared display labels.';
COMMENT ON FUNCTION geo.address_source IS 'Determine civic membership, match confidence and a permitted position from source reference data.';
COMMENT ON FUNCTION geo.begin_build IS 'Validate input receipts and reserve one bounded staging build for this transaction.';
COMMENT ON FUNCTION geo.build_key IS 'Compute a reproducible build identity from the publication, source digests and processing versions.';
COMMENT ON FUNCTION geo.check_receipt IS 'Validate source identity, size and dates for one address release input.';
COMMENT ON FUNCTION geo.civic_key IS 'Normalize a civic number and optional exponent for exact comparison.';
COMMENT ON FUNCTION geo.civic_label IS 'Render a source civic, metric or unnumbered address without inventing a house number.';
COMMENT ON FUNCTION geo.complete_build IS 'Prevent an unfinished address build from being committed.';
COMMENT ON FUNCTION geo.load_accesses IS 'Validate and add civic reference rows to an open address build.';
COMMENT ON FUNCTION geo.load_streets IS 'Validate and add street reference rows to an open address build.';
COMMENT ON FUNCTION geo.map_address IS 'Present an address lookup using the field and coordinate conventions of the Map reader.';
COMMENT ON FUNCTION geo.pin IS 'Resolve the active address snapshot and reject a stale expectation.';
COMMENT ON FUNCTION geo.require_staging IS 'Require the address build to be open in the current transaction.';
COMMENT ON FUNCTION geo.search_key IS 'Normalize Italian street spelling, abbreviations, punctuation and accents for candidate search.';
COMMENT ON FUNCTION geo.split_civic IS 'Separate a plausible trailing civic from a street query without losing the supplied text.';
COMMENT ON FUNCTION geo.status IS 'Report version metadata and counts for the selected address reference.';
COMMENT ON FUNCTION geo.street_candidates IS 'Rank bounded street matches by exact, prefix and word similarity within one build.';
COMMENT ON FUNCTION geo.suggest IS 'Assemble street type refinements and bounded street or civic suggestions with the selected snapshot.';
COMMENT ON FUNCTION i18n.require_target IS 'Check the catalogue and exact text unit before translation work.';
COMMENT ON FUNCTION i18n.resolve IS 'Resolve a selected translation or use the original text as a safe fallback.';
COMMENT ON FUNCTION i18n.unit IS 'Retain a language-tagged text version for an entity and field path.';

COMMIT;
