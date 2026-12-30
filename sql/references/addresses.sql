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
