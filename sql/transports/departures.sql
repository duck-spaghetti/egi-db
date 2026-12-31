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
