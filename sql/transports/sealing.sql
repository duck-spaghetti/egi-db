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
