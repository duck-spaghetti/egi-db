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
