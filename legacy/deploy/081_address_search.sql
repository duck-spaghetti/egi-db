-- EGI-218: Indexed catalogue suggestions and explicit, optional local estimates.
BEGIN;
CREATE EXTENSION IF NOT EXISTS pg_trgm WITH SCHEMA public;

CREATE FUNCTION address_catalog.search_key(value text) RETURNS text
LANGUAGE sql IMMUTABLE STRICT SET search_path=pg_catalog,pg_temp AS $$
 SELECT btrim(regexp_replace(regexp_replace(regexp_replace(regexp_replace(regexp_replace(
  lower(translate(value,'ÀÁÂÃÄÅàáâãäåÈÉÊËèéêëÌÍÎÏìíîïÒÓÔÕÖòóôõöÙÚÛÜùúûüÇç',
  'AAAAAAaaaaaaEEEEeeeeIIIIiiiiOOOOOoooooUUUUuuuuCc')),
  '^\s*v\.?le\.?(\s+|$)','viale '), '^\s*(p\.?zza|p\.?za)\.?(\s+|$)','piazza '),
  '^\s*l\.?go\.?(\s+|$)','largo '),'^\s*v\.(\s+|$)','via '),'[^[:alnum:]]+',' ','g'))
$$;
CREATE FUNCTION address_catalog.civic_key(value text) RETURNS text
LANGUAGE sql IMMUTABLE STRICT SET search_path=pg_catalog,pg_temp AS $$
 SELECT CASE WHEN lower(btrim(value)) ~ '^[0-9]+(?: */? *[a-z])?$'
  THEN (editorial.civic_key('Roma','Via Riferimento '||btrim(value)))[3] ELSE lower(btrim(value)) END
$$;
CREATE FUNCTION address_catalog.civic_label(number text, exponent text, specificity text, metric text, snc text)
RETURNS text LANGUAGE sql IMMUTABLE STRICT SET search_path=pg_catalog,pg_temp AS $$
 SELECT (CASE WHEN metric<>'' THEN 'metri '||metric ELSE number END)||
  CASE WHEN exponent<>'' THEN '/'||exponent ELSE '' END||
  CASE WHEN specificity<>'' THEN ' '||specificity ELSE '' END||
  CASE WHEN snc<>'' THEN ' SNC '||snc ELSE '' END
$$;

ALTER TABLE address_catalog.streets ADD COLUMN search_name text GENERATED ALWAYS AS(address_catalog.search_key(name)) STORED;
ALTER TABLE address_catalog.streets ADD COLUMN search_body text GENERATED ALWAYS AS(
 regexp_replace(address_catalog.search_key(name),'^[^ ]+ +','')) STORED;
ALTER TABLE address_catalog.accesses ADD COLUMN match_key text GENERATED ALWAYS AS(
 address_catalog.civic_key(address_catalog.civic_label(civic,exponent,specificity,metric,snc))) STORED;
ALTER TABLE address_catalog.accesses ADD COLUMN civic_number bigint GENERATED ALWAYS AS(
 CASE WHEN civic ~ '^[0-9]{1,5}$' AND exponent='' AND specificity='' AND metric='' AND snc='' THEN civic::bigint END) STORED;
CREATE INDEX catalog_street_name ON address_catalog.streets(snapshot_id,search_name text_pattern_ops);
CREATE INDEX catalog_street_body ON address_catalog.streets(snapshot_id,search_body text_pattern_ops);
-- Monthly bulk refreshes must expose ready-to-search indexes without a pending-list vacuum.
CREATE INDEX catalog_street_name_trgm ON address_catalog.streets USING gin(search_name public.gin_trgm_ops) WITH (fastupdate=off);
CREATE INDEX catalog_street_body_trgm ON address_catalog.streets USING gin(search_body public.gin_trgm_ops) WITH (fastupdate=off);
CREATE INDEX catalog_civic_match ON address_catalog.accesses(snapshot_id,street_id,match_key text_pattern_ops);
CREATE INDEX catalog_civic_anchor ON address_catalog.accesses(snapshot_id,street_id,(civic_number % 2),civic_number)
 WHERE point_m IS NOT NULL AND civic_number IS NOT NULL;

CREATE FUNCTION address_catalog.split_civic(value text) RETURNS text[]
LANGUAGE sql IMMUTABLE STRICT SET search_path=pg_catalog,pg_temp AS $$
 SELECT regexp_match(btrim(value),'^(.+?)[ ,]+([0-9]+(?: */? *[[:alpha:]]+)?)\s*$')
$$;

CREATE FUNCTION address_catalog.pin(expected uuid DEFAULT NULL) RETURNS uuid
LANGUAGE plpgsql STABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE identifier uuid;
BEGIN
 SELECT snapshot_id INTO identifier FROM address_catalog.active;
 IF identifier IS NULL THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='catalogue_unavailable'; END IF;
 IF expected IS NOT NULL AND expected<>identifier THEN
  RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='catalogue_snapshot_changed';
 END IF;
 RETURN identifier;
END $$;

CREATE FUNCTION address_catalog.address(street text, civic text DEFAULT NULL, snapshot uuid DEFAULT NULL,
 allow_approximate_coordinates boolean DEFAULT false) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE identifier uuid:=address_catalog.pin(snapshot); road address_catalog.streets;
 access address_catalog.accesses; low_anchor address_catalog.accesses; high_anchor address_catalog.accesses;
 found_count bigint; membership text:='not_applicable'; point_kind text:='absent'; point jsonb;
 point_geometry public.geometry; numeric_civic bigint; distance_m double precision; reason text:='not_requested';
 rendered text; typed text:=nullif(btrim(civic),'');
BEGIN
 IF street IS NULL OR length(street)>10 OR length(coalesce(civic,''))>200 OR allow_approximate_coordinates IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_catalogue_address';
 END IF;
 SELECT * INTO road FROM address_catalog.streets WHERE snapshot_id=identifier AND street_id=street;
 IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='catalogue_street_missing'; END IF;
 IF typed IS NULL THEN
  IF allow_approximate_coordinates AND road.representative_access_id IS NOT NULL THEN
   SELECT * INTO access FROM address_catalog.accesses WHERE snapshot_id=identifier AND access_id=road.representative_access_id;
   point_kind:='street_representative'; reason:='access_distribution_representative';
  ELSIF allow_approximate_coordinates THEN reason:='no_source_points'; END IF;
 ELSE
  SELECT count(*) INTO found_count FROM address_catalog.accesses
  WHERE snapshot_id=identifier AND street_id=street AND match_key=address_catalog.civic_key(typed);
  membership:=CASE WHEN found_count>0 THEN 'catalogued' ELSE 'free' END;
  IF found_count>1 THEN
   reason:='ambiguous_civic';
  ELSIF found_count=1 THEN
   SELECT * INTO access FROM address_catalog.accesses
   WHERE snapshot_id=identifier AND street_id=street AND match_key=address_catalog.civic_key(typed);
   IF access.point_m IS NOT NULL THEN point_kind:='source_civic'; reason:='source_coordinates';
   ELSE reason:='source_coordinates_absent'; END IF;
  ELSE reason:='uncatalogued_civic'; END IF;
  IF point_kind='absent' AND found_count<=1 AND allow_approximate_coordinates THEN
   IF typed !~ '^[0-9]{1,5}$' THEN reason:='unsupported_interpolation_civic';
   ELSE
    numeric_civic:=typed::bigint;
    SELECT * INTO low_anchor FROM address_catalog.accesses WHERE snapshot_id=identifier AND street_id=street
     AND point_m IS NOT NULL AND civic_number % 2=numeric_civic % 2 AND civic_number<numeric_civic
     ORDER BY civic_number DESC,access_id LIMIT 1;
    SELECT * INTO high_anchor FROM address_catalog.accesses WHERE snapshot_id=identifier AND street_id=street
     AND point_m IS NOT NULL AND civic_number % 2=numeric_civic % 2 AND civic_number>numeric_civic
     ORDER BY civic_number,access_id LIMIT 1;
    IF low_anchor.access_id IS NULL OR high_anchor.access_id IS NULL THEN reason:='insufficient_anchors';
    ELSIF EXISTS(SELECT FROM address_catalog.accesses WHERE snapshot_id=identifier AND street_id=street AND point_m IS NOT NULL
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
  THEN address_catalog.civic_label(access.civic,access.exponent,access.specificity,access.metric,access.snc) ELSE typed END ELSE '' END||', Roma';
 RETURN jsonb_build_object('schema_version',1,'snapshot_id',identifier,'street_id',street,'access_id',
  CASE WHEN found_count=1 THEN access.access_id END,'id',identifier::text||':'||street||
  CASE WHEN found_count=1 THEN ':'||access.access_id ELSE '' END,
  'kind',CASE WHEN typed IS NULL THEN 'street' ELSE 'civic' END,'label',rendered,'membership',membership,
  'address',jsonb_build_object('street',road.name,'civic',CASE WHEN typed IS NULL THEN NULL
   WHEN found_count=1 THEN address_catalog.civic_label(access.civic,access.exponent,access.specificity,access.metric,access.snc) ELSE typed END,
   'city','Roma','municipality_code','058091','province',NULL,'zip',NULL,'country','IT','original',civic,'formatted_address',rendered),
  'original',jsonb_build_object('street_id',street,'civic',civic),
  'civic_components',CASE WHEN found_count=1 THEN jsonb_build_object('number',access.civic,'exponent',access.exponent,
   'specificity',access.specificity,'metric',access.metric,'snc',access.snc) END,
  'source_fields',CASE WHEN found_count=1 THEN access.source_fields ELSE road.source_fields END,
  'point',point,'point_kind',point_kind,'diagnoses',jsonb_build_array(reason),'catalogue',address_catalog.status());
END $$;

CREATE FUNCTION address_catalog.street_candidates(identifier uuid, query text)
RETURNS TABLE(street_id text,tier integer,score real)
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp SET pg_trgm.word_similarity_threshold='0.5' AS $$
 -- Materialize tiny normalized keys once, rather than evaluating regexes per street.
 WITH keys AS MATERIALIZED (
  SELECT DISTINCT address_catalog.search_key(value) AS key FROM unnest(ARRAY[query,
    (address_catalog.split_civic(query))[1]]) value
  WHERE value IS NOT NULL AND length(address_catalog.search_key(value))>=3
 ), matches AS (
  SELECT s.street_id,CASE WHEN s.search_name=k.key OR s.search_body=k.key THEN 0
   WHEN s.search_name LIKE k.key||'%' OR s.search_body LIKE k.key||'%' OR s.search_body LIKE '% '||k.key||'%' THEN 1 ELSE 2 END AS tier,
   greatest(public.word_similarity(k.key,s.search_name),public.word_similarity(k.key,s.search_body)) AS score
  FROM keys k JOIN address_catalog.streets s ON s.snapshot_id=identifier AND
   (s.search_name LIKE k.key||'%' OR s.search_body LIKE k.key||'%' OR s.search_body LIKE '% '||k.key||'%'
    OR s.search_name OPERATOR(public.%>) k.key OR s.search_body OPERATOR(public.%>) k.key)
 ), distinct_roads AS (
  SELECT DISTINCT ON(street_id) * FROM matches ORDER BY street_id,tier,score DESC
 ) SELECT * FROM distinct_roads ORDER BY tier,score DESC,street_id LIMIT 30
$$;

CREATE FUNCTION address_catalog.suggest(query text, street text DEFAULT NULL, snapshot uuid DEFAULT NULL,
 allow_approximate_coordinates boolean DEFAULT false, input_revision text DEFAULT NULL) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE identifier uuid:=address_catalog.pin(snapshot); q text:=btrim(query); key text; candidate record;
 results jsonb:='[]'; item jsonb; parsed text[]; road address_catalog.streets; outcome text:='no_match';
BEGIN
 IF query IS NULL OR length(query)>200 OR length(coalesce(input_revision,''))>200 OR allow_approximate_coordinates IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_catalogue_query';
 END IF;
 key:=address_catalog.search_key(q);
 IF street IS NOT NULL THEN
  SELECT * INTO road FROM address_catalog.streets WHERE snapshot_id=identifier AND street_id=street;
  IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='catalogue_street_missing'; END IF;
  IF q ~ '^[0-9]' THEN
   key:=replace(replace(replace(address_catalog.civic_key(q),'\','\\'),'%','\%'),'_','\_');
   FOR candidate IN SELECT a.* FROM address_catalog.accesses a
    WHERE a.snapshot_id=identifier AND a.street_id=street AND
     (a.match_key LIKE key||'%' OR a.metric<>'' AND a.metric LIKE key||'%')
    ORDER BY CASE WHEN a.match_key=address_catalog.civic_key(q) THEN 0 ELSE 1 END,
     CASE WHEN a.metric ~ '^[0-9]{1,6}$' THEN a.metric::numeric
      WHEN a.civic ~ '^[0-9]{1,5}$' THEN a.civic::numeric END NULLS LAST,
     a.civic,a.exponent,a.specificity,a.metric,a.snc,a.access_id LIMIT 10
   LOOP
    item:=address_catalog.address(street,address_catalog.civic_label(candidate.civic,
      candidate.exponent,candidate.specificity,candidate.metric,candidate.snc),identifier,allow_approximate_coordinates);
    item:=jsonb_set(item,'{address,original}',to_jsonb(query));
    results:=results||jsonb_build_array(item);
   END LOOP;
  ELSE outcome:='insufficient_input'; END IF;
 ELSIF length(q)<3 OR length(key)<3 THEN outcome:='insufficient_input';
 ELSE
  -- Types refine the same free-text search; they never create a compulsory selection step.
  FOR candidate IN SELECT DISTINCT split_part(search_name,' ',1) AS name FROM address_catalog.streets
   WHERE snapshot_id=identifier AND search_name LIKE key||'%' AND position(' ' IN key)=0
   ORDER BY name LIMIT 3
  LOOP
   results:=results||jsonb_build_array(jsonb_build_object('id','type:'||candidate.name,'kind','street_type',
    'label',upper(candidate.name),'refinement',candidate.name||' ','snapshot_id',identifier));
  END LOOP;
  parsed:=address_catalog.split_civic(q);
  FOR candidate IN SELECT * FROM address_catalog.street_candidates(identifier,q) LOOP
   EXIT WHEN jsonb_array_length(results)>=10;
   SELECT * INTO road FROM address_catalog.streets WHERE snapshot_id=identifier AND street_id=candidate.street_id;
   IF parsed IS NOT NULL AND road.search_name<>key AND road.search_body<>key AND
    address_catalog.search_key(parsed[1]) IN (road.search_name,road.search_body) THEN
    item:=address_catalog.address(road.street_id,parsed[2],identifier,allow_approximate_coordinates);
   ELSE item:=address_catalog.address(road.street_id,NULL,identifier,allow_approximate_coordinates); END IF;
   item:=jsonb_set(item,'{address,original}',to_jsonb(query));
   results:=results||jsonb_build_array(item);
  END LOOP;
 END IF;
 IF jsonb_array_length(results)>0 THEN outcome:='found'; END IF;
 RETURN jsonb_build_object('schema_version',1,'outcome',outcome,'suggestions',results,'snapshot_id',identifier,'original',query,
  'input_revision',input_revision,'catalogue',address_catalog.status());
END $$;

REVOKE ALL ON ALL FUNCTIONS IN SCHEMA address_catalog FROM PUBLIC;
GRANT EXECUTE ON FUNCTION address_catalog.address(text,text,uuid,boolean),
 address_catalog.suggest(text,text,uuid,boolean,text) TO egi_catalog_reader;
COMMIT;
