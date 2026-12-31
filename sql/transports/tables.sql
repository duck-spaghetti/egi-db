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
