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
