CREATE FUNCTION transports.validate_identity(p_feed text,p_version text) RETURNS void
LANGUAGE plpgsql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    IF (p_feed IN ('roma_mobilita','trenitalia') AND p_version<>'') IS NOT TRUE THEN
        RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_transport_identity';
    END IF;
END $$;

CREATE FUNCTION transports.loading(p_load uuid) RETURNS transports.versions
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE staged transports.versions; who uuid:=access.machine();
BEGIN
    PERFORM access.require_write();
    PERFORM access.check_input(p_load IS NOT NULL,'missing_load');
    SELECT * INTO staged FROM transports.versions
    WHERE version_key=p_load AND completed_at IS NULL AND loaded_by=who
      AND origin_pid=pg_backend_pid() AND origin_xid=pg_current_xact_id();
    PERFORM access.authorize(FOUND);
    RETURN staged;
END $$;

CREATE FUNCTION api.transport_begin_load(p_feed text,p_version text,p_sha256 text,p_format text,p_expected jsonb)
RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.machine(); result uuid;
BEGIN
    PERFORM access.require_write();
    PERFORM transports.validate_identity(p_feed,p_version);
    PERFORM access.check_input(p_sha256 ~ '^[0-9a-f]{64}$' AND p_format='egi-transport/6'
        AND p_version=p_sha256||'-6','invalid_manifest');
    PERFORM access.check_input(access.shape(p_expected,ARRAY['patterns','trips','departure_rows','minute_count']),
        'expected_counts_required');
    PERFORM access.check_input(NOT EXISTS (
        SELECT FROM jsonb_each(p_expected) WHERE jsonb_typeof(value)<>'number'
        OR value::text !~ '^[0-9]+$' OR value>'9223372036854775807'::jsonb),'invalid_counts');
    -- Serialize only identical keys. A collision can delay unrelated work,
    -- but final equality always uses the full pair and normalized rows.
    PERFORM pg_advisory_xact_lock(hashtextextended(jsonb_build_array(p_feed,p_version)::text,703));
    INSERT INTO transports.versions(feed,version,sha256,manifest_format,patterns,trips,
        departure_rows,minute_count,loaded_by)
    VALUES(p_feed,p_version,p_sha256,p_format,(p_expected->>'patterns')::bigint,
        (p_expected->>'trips')::bigint,(p_expected->>'departure_rows')::bigint,
        (p_expected->>'minute_count')::bigint,who) RETURNING version_key INTO result;
    RETURN result;
END $$;

CREATE FUNCTION api.transport_append(p_load uuid,p_part text,p_rows jsonb) RETURNS bigint
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE amount bigint; fields text[];
BEGIN
    PERFORM transports.loading(p_load);
    PERFORM access.check_input(p_part IN ('patterns','trips','departures')
        AND jsonb_typeof(p_rows)='array','invalid_transport_part');
    PERFORM access.check_input(jsonb_array_length(p_rows) BETWEEN 1 AND 5000,'invalid_chunk_size');
    fields:=CASE p_part WHEN 'patterns' THEN ARRAY['pattern','route_id','direction_id','headsign']
        WHEN 'trips' THEN ARRAY['trip_id','pattern']
        ELSE ARRAY['stop_id','pattern','service_id','minutes'] END;
    -- Validate JSON before PostgreSQL's record conversion can coerce strings
    -- to numbers (or the reverse). Opaque identifiers are preserved verbatim.
    PERFORM access.check_input(NOT EXISTS (
        SELECT FROM jsonb_array_elements(p_rows) AS x(r)
        WHERE NOT access.shape(r,fields)
           OR jsonb_typeof(r->'pattern')<>'number' OR r->>'pattern' !~ '^[1-9][0-9]*$'
           OR r->'pattern'>'2147483647'::jsonb
           OR CASE p_part
              WHEN 'patterns' THEN jsonb_typeof(r->'route_id')<>'string' OR r->>'route_id'=''
                   OR jsonb_typeof(r->'direction_id')<>'string' OR jsonb_typeof(r->'headsign')<>'string'
              WHEN 'trips' THEN jsonb_typeof(r->'trip_id')<>'string' OR r->>'trip_id'=''
              ELSE jsonb_typeof(r->'stop_id')<>'string' OR r->>'stop_id'=''
                   OR jsonb_typeof(r->'service_id')<>'string' OR r->>'service_id'=''
                   OR jsonb_typeof(r->'minutes')<>'array'
                   OR EXISTS (SELECT FROM jsonb_array_elements(r->'minutes') AS t(m)
                              WHERE jsonb_typeof(m)<>'number' OR m::text !~ '^[0-9]{1,4}$')
              END),'invalid_transport_row');
    CASE p_part
        WHEN 'patterns' THEN
            INSERT INTO transports.patterns
            SELECT p_load,pattern,route_id,direction_id,headsign
            FROM jsonb_to_recordset(p_rows) r(pattern integer,route_id text,direction_id text,headsign text);
        WHEN 'trips' THEN
            INSERT INTO transports.trips
            SELECT p_load,r.trip_id,r.pattern,p.route_id,p.direction_id,p.headsign
            FROM jsonb_to_recordset(p_rows) r(trip_id text,pattern integer)
            LEFT JOIN transports.patterns p ON p.version_key=p_load AND p.pattern=r.pattern;
        ELSE
            INSERT INTO transports.departures
            SELECT p_load,r.stop_id,r.pattern,r.service_id,p.route_id,p.direction_id,p.headsign,r.minutes
            FROM jsonb_to_recordset(p_rows) r(stop_id text,pattern integer,service_id text,minutes integer[])
            LEFT JOIN transports.patterns p ON p.version_key=p_load AND p.pattern=r.pattern;
    END CASE;
    GET DIAGNOSTICS amount=ROW_COUNT;
    RETURN amount;
EXCEPTION WHEN foreign_key_violation OR check_violation OR not_null_violation
        OR invalid_text_representation OR numeric_value_out_of_range THEN
    RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_transport_row';
END $$;
