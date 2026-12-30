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
