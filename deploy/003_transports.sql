-- Deploy egi_catalogue:003_transports
-- requires: 002_access
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
CREATE SCHEMA transports AUTHORIZATION egi_core_owner;
SET LOCAL ROLE egi_core_owner;

COMMENT ON SCHEMA transports IS 'Immutable scheduled departures for one exact manifest version in one feed.';

CREATE TABLE transports.versions (
    version_key uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    feed text COLLATE "C" NOT NULL CHECK (feed IN ('roma_mobilita','trenitalia')),
    version text COLLATE "C" NOT NULL,
    sha256 text NOT NULL CHECK (sha256 ~ '^[0-9a-f]{64}$'),
    manifest_format text NOT NULL CHECK (manifest_format='egi-transport/6'),
    patterns bigint NOT NULL CHECK (patterns>=0),
    trips bigint NOT NULL CHECK (trips>=0),
    departure_rows bigint NOT NULL CHECK (departure_rows>=0),
    minute_count bigint NOT NULL CHECK (minute_count>=0),
    loaded_by uuid NOT NULL REFERENCES access.actors,
    origin_xid xid8 NOT NULL DEFAULT pg_current_xact_id(),
    origin_pid integer NOT NULL DEFAULT pg_backend_pid(),
    started_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    completed_at timestamptz,
    CHECK (version=sha256||'-6')
);
CREATE UNIQUE INDEX version_identity ON transports.versions(feed,version) WHERE completed_at IS NOT NULL;
CREATE TABLE transports.patterns (
    version_key uuid NOT NULL REFERENCES transports.versions,
    pattern integer NOT NULL CHECK (pattern>0),
    route_id text COLLATE "C" NOT NULL CHECK (route_id<>''),
    direction_id text COLLATE "C" NOT NULL,
    headsign text COLLATE "C" NOT NULL,
    PRIMARY KEY (version_key,pattern)
);
-- A destination is immutable for a sealed export. Copy the three display
-- fields from the authoritative pattern on insert. This avoids building
-- a hash of the entire pattern set for a single stop or a few predictions.
CREATE TABLE transports.trips (
    version_key uuid NOT NULL,
    trip_id text COLLATE "C" NOT NULL CHECK (trip_id<>''),
    pattern integer NOT NULL,
    route_id text COLLATE "C" NOT NULL,
    direction_id text COLLATE "C" NOT NULL,
    headsign text COLLATE "C" NOT NULL,
    PRIMARY KEY (version_key,trip_id),
    FOREIGN KEY (version_key,pattern) REFERENCES transports.patterns
);
CREATE FUNCTION transports.sorted_minutes(times integer[]) RETURNS boolean
LANGUAGE plpgsql IMMUTABLE STRICT SET search_path=pg_catalog,pg_temp AS $$
DECLARE m integer; previous integer:=-1;
BEGIN
    IF cardinality(times) NOT BETWEEN 1 AND 2880 OR array_ndims(times)<>1 OR array_lower(times,1)<>1 THEN
        RETURN false;
    END IF;
    FOREACH m IN ARRAY times LOOP
        IF m IS NULL OR m<=previous OR m>2879 THEN RETURN false; END IF;
        previous:=m;
    END LOOP;
    RETURN true;
END $$;
CREATE TABLE transports.departures (
    version_key uuid NOT NULL,
    stop_id text COLLATE "C" NOT NULL CHECK (stop_id<>''),
    pattern integer NOT NULL,
    service_id text COLLATE "C" NOT NULL CHECK (service_id<>''),
    route_id text COLLATE "C" NOT NULL,
    direction_id text COLLATE "C" NOT NULL,
    headsign text COLLATE "C" NOT NULL,
    minutes integer[] NOT NULL CHECK (transports.sorted_minutes(minutes)),
    PRIMARY KEY (version_key,stop_id,pattern,service_id),
    FOREIGN KEY (version_key,pattern) REFERENCES transports.patterns
);
-- Delete replay data by version. The reverse indexes avoid repeated scans
-- by pattern foreign keys and also support the trip coverage check.
CREATE INDEX trips_by_pattern ON transports.trips(version_key,pattern);
CREATE INDEX departures_by_pattern ON transports.departures(version_key,pattern);

COMMENT ON TABLE transports.versions IS 'One captured feed edition. Totals declared at begin become verified counts on successful finish.';
COMMENT ON COLUMN transports.versions.sha256 IS 'Digest of the original Rome ZIP or compressed NeTEx capture, before conversion.';
COMMENT ON COLUMN transports.versions.completed_at IS 'Null while staging. A deferred guard prevents an unfinished commit.';
COMMENT ON TABLE transports.patterns IS 'One route, direction and destination tuple in one edition. Empty labels are significant.';
COMMENT ON COLUMN transports.patterns.pattern IS 'Positive local handle. Renumbering it alone is an identical replay.';
COMMENT ON TABLE transports.trips IS 'One exported GTFS trip including trips with no departures, for realtime direction lookup.';
COMMENT ON TABLE transports.departures IS 'One sorted boarding list for an edition, stop, pattern and service day identifier.';
COMMENT ON COLUMN transports.departures.minutes IS 'Distinct GTFS service-day minutes from midnight inclusive, 0 to 2879. No calendar filtering.';

CREATE FUNCTION transports.require_finish() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    IF EXISTS (SELECT FROM transports.versions WHERE version_key=NEW.version_key AND completed_at IS NULL) THEN
        RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='transport_load_unfinished';
    END IF;
    RETURN NULL;
END $$;
CREATE CONSTRAINT TRIGGER finish_required AFTER INSERT ON transports.versions
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION transports.require_finish();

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

-- Compare the two projections as sets. The PKs and the one-to-one
-- mapping of tuples to local handles rule out multiplicity differences.
CREATE FUNCTION transports.same_export(a uuid,b uuid) RETURNS boolean
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    WITH journeys AS MATERIALIZED (
        SELECT version_key,trip_id,route_id,direction_id,headsign
        FROM transports.trips
        WHERE version_key IN (a,b)
    ), groups AS MATERIALIZED (
        SELECT version_key,stop_id,route_id,direction_id,headsign,service_id,minutes
        FROM transports.departures
        WHERE version_key IN (a,b)
    )
    SELECT NOT EXISTS (SELECT FROM journeys GROUP BY trip_id,route_id,direction_id,headsign
                       HAVING count(*)<>2)
       AND NOT EXISTS (SELECT FROM groups GROUP BY stop_id,route_id,direction_id,headsign,service_id,minutes
                       HAVING count(*)<>2)
$$;

CREATE FUNCTION api.transport_finish(p_load uuid) RETURNS text
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE staged transports.versions:=transports.loading(p_load); prior transports.versions;
BEGIN
    PERFORM access.check_input(
        (SELECT count(*) FROM transports.patterns WHERE version_key=p_load)=staged.patterns
        AND (SELECT count(*) FROM transports.trips WHERE version_key=p_load)=staged.trips
        AND (SELECT count(*)=staged.departure_rows AND coalesce(sum(cardinality(minutes)),0)=staged.minute_count
             FROM transports.departures WHERE version_key=p_load),'transport_count_mismatch');
    PERFORM access.check_input(NOT EXISTS (
        SELECT FROM transports.patterns WHERE version_key=p_load
        GROUP BY route_id,direction_id,headsign HAVING count(*)>1),'duplicate_transport_pattern');
    PERFORM access.check_input(NOT EXISTS (
        SELECT FROM transports.patterns p WHERE p.version_key=p_load AND NOT EXISTS (
            SELECT FROM transports.trips t WHERE t.version_key=p_load AND t.pattern=p.pattern)),
        'pattern_without_trip');
    SELECT * INTO prior FROM transports.versions WHERE feed=staged.feed AND version=staged.version
        AND completed_at IS NOT NULL;
    IF NOT FOUND THEN
        UPDATE transports.versions SET completed_at=clock_timestamp() WHERE version_key=p_load;
        RETURN 'created';
    END IF;
    IF (prior.sha256,prior.manifest_format,prior.patterns,prior.trips,prior.departure_rows,prior.minute_count)
        IS DISTINCT FROM
       (staged.sha256,staged.manifest_format,staged.patterns,staged.trips,staged.departure_rows,staged.minute_count)
       OR NOT transports.same_export(prior.version_key,p_load) THEN
        RAISE EXCEPTION USING ERRCODE='23505',MESSAGE='transport_version_conflict';
    END IF;
    DELETE FROM transports.departures WHERE version_key=p_load;
    DELETE FROM transports.trips WHERE version_key=p_load;
    DELETE FROM transports.patterns WHERE version_key=p_load;
    DELETE FROM transports.versions WHERE version_key=p_load;
    RETURN 'replayed';
END $$;

CREATE FUNCTION api.transport_version(p_feed text,p_version text)
RETURNS TABLE(sha256 text,manifest_format text,patterns bigint,trips bigint,departure_rows bigint,minute_count bigint)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM access.machine();
    PERFORM transports.validate_identity(p_feed,p_version);
    RETURN QUERY SELECT v.sha256,v.manifest_format,v.patterns,v.trips,v.departure_rows,v.minute_count
        FROM transports.versions v WHERE v.feed=p_feed AND v.version=p_version AND v.completed_at IS NOT NULL;
END $$;

CREATE FUNCTION transports.exact(p_feed text,p_version text) RETURNS uuid
LANGUAGE plpgsql STABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE key uuid;
BEGIN
    PERFORM access.machine();
    PERFORM transports.validate_identity(p_feed,p_version);
    SELECT version_key INTO key FROM transports.versions
        WHERE feed=p_feed AND version=p_version AND completed_at IS NOT NULL;
    IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='transport_version_absent'; END IF;
    RETURN key;
END $$;

CREATE FUNCTION transports.check_ids(ids text[]) RETURNS void
LANGUAGE plpgsql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    IF ids IS NULL OR coalesce(array_ndims(ids),1)<>1 THEN
        RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_transport_ids';
    END IF;
    IF array_position(ids,NULL) IS NOT NULL OR array_position(ids,'') IS NOT NULL THEN
        RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_transport_ids';
    END IF;
END $$;

CREATE FUNCTION api.transport_departures(p_feed text,p_version text,p_stop_ids text[],p_route_ids text[] DEFAULT NULL)
RETURNS TABLE(stop_id text,route_id text,direction_id text,headsign text,service_id text,minutes integer[])
LANGUAGE plpgsql STABLE SECURITY DEFINER
SET plan_cache_mode=force_generic_plan SET search_path=pg_catalog,pg_temp AS $$
DECLARE key uuid:=transports.exact(p_feed,p_version);
BEGIN
    PERFORM transports.check_ids(p_stop_ids);
    IF p_route_ids IS NOT NULL THEN PERFORM transports.check_ids(p_route_ids); END IF;
    RETURN QUERY
        SELECT d.stop_id,d.route_id,d.direction_id,d.headsign,d.service_id,d.minutes
        FROM transports.departures d
        WHERE d.version_key=key AND d.stop_id=ANY(p_stop_ids)
          AND (p_route_ids IS NULL OR d.route_id=ANY(p_route_ids));
END $$;

CREATE FUNCTION api.transport_trip_patterns(p_feed text,p_version text,p_trip_ids text[])
RETURNS TABLE(trip_id text,route_id text,direction_id text,headsign text)
LANGUAGE plpgsql STABLE SECURITY DEFINER
SET plan_cache_mode=force_generic_plan SET search_path=pg_catalog,pg_temp AS $$
DECLARE key uuid:=transports.exact(p_feed,p_version);
BEGIN
    PERFORM transports.check_ids(p_trip_ids);
    RETURN QUERY
        SELECT t.trip_id,t.route_id,t.direction_id,t.headsign
        FROM transports.trips t
        WHERE t.version_key=key AND t.trip_id=ANY(p_trip_ids);
END $$;

GRANT EXECUTE ON FUNCTION api.transport_version TO egi_transport_reader,egi_transport_loader;
GRANT EXECUTE ON FUNCTION api.transport_departures,api.transport_trip_patterns TO egi_transport_reader;
GRANT EXECUTE ON FUNCTION api.transport_begin_load,api.transport_append,api.transport_finish TO egi_transport_loader;

COMMENT ON FUNCTION api.transport_begin_load IS 'Reserve one exact edition for a single transaction using the capture manifest and normalized totals.';
COMMENT ON FUNCTION api.transport_append IS 'Append one of three typed JSON sections in chunks of at most 5,000 rows.';
COMMENT ON FUNCTION api.transport_finish IS 'Check totals and complete trip coverage, then seal a new edition or verify exact semantic replay.';
COMMENT ON FUNCTION api.transport_version IS 'Probe one completed version by exact pair. Empty means unavailable.';
COMMENT ON FUNCTION api.transport_departures IS 'Return boarding times grouped by stop, pattern and service for a specific feed edition.';
COMMENT ON FUNCTION api.transport_trip_patterns IS 'Resolve exported trips to route, direction and headsign, including trips with no boardings.';

COMMENT ON COLUMN transports.versions.version_key IS 'Internal edition key. The public identity is feed and version.';
COMMENT ON COLUMN transports.versions.feed IS 'Canonical importer root identifier.';
COMMENT ON COLUMN transports.versions.version IS 'Importer ID consisting of the capture digest, a hyphen and the format revision.';
COMMENT ON COLUMN transports.versions.manifest_format IS 'Exact interchange contract identifier.';
COMMENT ON COLUMN transports.versions.patterns IS 'Declared count of distinct direction and destination combinations by route.';
COMMENT ON COLUMN transports.versions.trips IS 'Number of exported trips, including trips without boardings.';
COMMENT ON COLUMN transports.versions.departure_rows IS 'Number of distinct stop, pattern and calendar groups.';
COMMENT ON COLUMN transports.versions.minute_count IS 'Total integer minutes across all departure arrays, counting elements.';
COMMENT ON COLUMN transports.versions.loaded_by IS 'Registered actor that supplied the data.';
COMMENT ON COLUMN transports.versions.origin_xid IS 'Full transaction that owns this load handle.';
COMMENT ON COLUMN transports.versions.origin_pid IS 'Backend process that began this load.';
COMMENT ON COLUMN transports.versions.started_at IS 'Instant processing began.';
COMMENT ON COLUMN transports.patterns.version_key IS 'Internal edition key. The public identity is feed and version.';
COMMENT ON COLUMN transports.patterns.route_id IS 'Opaque GTFS route key, independent across editions.';
COMMENT ON COLUMN transports.patterns.direction_id IS 'GTFS direction string including an empty value.';
COMMENT ON COLUMN transports.patterns.headsign IS 'Advertised destination string including an empty value.';
COMMENT ON COLUMN transports.trips.version_key IS 'Internal edition key. The public identity is feed and version.';
COMMENT ON COLUMN transports.trips.trip_id IS 'Opaque journey key used by realtime predictions.';
COMMENT ON COLUMN transports.trips.pattern IS 'Positive code local to this edition. Replays may renumber patterns consistently.';
COMMENT ON COLUMN transports.departures.version_key IS 'Internal edition key. The public identity is feed and version.';
COMMENT ON COLUMN transports.departures.stop_id IS 'Opaque GTFS stop code. Preserve case and leading zeroes.';
COMMENT ON COLUMN transports.departures.pattern IS 'Positive code local to this edition. Replays may renumber patterns consistently.';
COMMENT ON COLUMN transports.departures.service_id IS 'Opaque calendar key resolved by the network manifest.';
COMMENT ON COLUMN transports.trips.route_id IS 'Immutable copy of the exact pattern route_id supplied by the feed.';
COMMENT ON COLUMN transports.trips.direction_id IS 'Immutable copy of the exact pattern direction_id supplied by the feed.';
COMMENT ON COLUMN transports.trips.headsign IS 'Immutable copy of the exact pattern headsign supplied by the feed.';
COMMENT ON COLUMN transports.departures.route_id IS 'Immutable copy of the exact pattern route_id supplied by the feed.';
COMMENT ON COLUMN transports.departures.direction_id IS 'Immutable copy of the exact pattern direction_id supplied by the feed.';
COMMENT ON COLUMN transports.departures.headsign IS 'Immutable copy of the exact pattern headsign supplied by the feed.';

COMMENT ON FUNCTION transports.check_ids IS 'Require a single array dimension and nonempty opaque IDs, allowing an empty list.';
COMMENT ON FUNCTION transports.exact IS 'Resolve a complete edition for an authorized machine or raise P0002 when absent.';
COMMENT ON FUNCTION transports.loading IS 'Bind the staging UUID to its actor, backend and current transaction.';
COMMENT ON FUNCTION transports.require_finish IS 'Reject a commit if the inserted edition still has no completion timestamp.';
COMMENT ON FUNCTION transports.same_export IS 'Compare both resolved trip and departure sets across editions independently of input sequence and local numbers.';
COMMENT ON FUNCTION transports.sorted_minutes IS 'Require a nonempty one-dimensional list of strictly increasing integer service-day minutes from 0 to 2879.';
COMMENT ON FUNCTION transports.validate_identity IS 'Validate the feed key and nonempty manifest identity without selecting a default version.';

COMMIT;
